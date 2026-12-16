module Tradedoc
  # Schematron is an ISO rules-based validation language. The rules are defined in
  # XML using XPath and functions. For example a rule may say that:
  #   "the numeric value of node X must be greater than the value of (node Y + node Z)"
  #
  # Validating an XML document with a Schematron rules file (.sch) requires a few steps:
  #   1. Transform the .sch files into an XSLT validation stylesheet (only needed when rules change)
  #   2. Transform the XML file with the XSL validation validate to generate a report
  #   3. Parse/review the report for any errors
  #
  # Schematron relies on XSLT 2.0 and XPath 2.0, neither of which are supported by
  # libxslt on Linux which is what Nokogiri uses.
  #
  # The de facto standard for doing this validation is with Java and specifically the
  # Saxon library which is an XML/XPath processor. SaxonC is a precompiled binary
  # that includes only what's needed to run Saxon. This avoids having to install Java.
  #
  # To keep things simple, Saxon and SchXslt2 are all rolled-up into one module.
  class Schematron
    require "delegate"

    Error = Class.new(Tradedoc::Error)
    DependencyError = Class.new(Error)
    ValidationFailure = Data.define(:test_id, :test_expression, :location, :message, :level, :kind)

    SVRL_NS = {"svrl" => "http://purl.oclc.org/dsdl/svrl"}.freeze
    LEVEL = [:info, :warning, :error, :fatal].freeze
    private_constant :SVRL_NS, :LEVEL

    class ValidationResults < SimpleDelegator
      # Given a level, get all failures with this severity/level or higher
      #
      # @param level [String | Symbol]
      # @return [Array]
      def level_gteq(level)
        level_index = LEVEL.index(level.to_sym)
        if level_index.nil?
          raise Error, "invalid level '#{level}'"
        end

        select { LEVEL.index(it.level) >= level_index }
      end

      # Get errors with this level/severity
      #
      # @param level [String | Symbol]
      # @return [Array]
      def at_level(level)
        level_index = LEVEL.index(level.to_sym)

        select { LEVEL.index(it.level) == level_index }
      end

      LEVEL.each do |level|
        define_method(level) { at_level(level) }
      end
    end

    attr_reader :saxon_home, :schxslt2_path

    # @param home [String] Path to the directory with SaxonC-HE, schxslt2, and rules
    def initialize(home: nil)
      @home ||= ENV.fetch("SCHEMATRON_HOME", "vendor/schematron")
      entries = Dir.entries(@home)

      if entries.grep(/\ASaxonCHE-/) in [String => path]
        @saxon_home = File.join(@home, path)
      end

      if entries.grep(/\Aschxslt2.*\.xsl\z/) in [String => path]
        @schxslt2_path = File.join(@home, path)
      end

      if (problems = configuration_problems).any?
        warn "configuration problems: #{problems}"
      end
    end

    def rules_dir
      File.join(@home, "rules")
    end

    def available?
      configuration_problems.none?
    end

    def configuration_problems
      problems = []

      if @saxon_home.nil?
        problems.push("Missing SaxonC-HE. Looked in #{@home}")
      end

      problems
    end

    # Given the path to a rules (.sch) file, transform it with SchXslt2 to
    # a validation stylesheet.
    #
    # This only needs to be done when adding a new rules file or when the
    # rules file has changed.
    #
    # @param sch_file [String] Path to the rules file
    # @param outpath [String] Where to write the .xsl file
    #   Defaults to being a sibling of the .sch file e.g. rules.sch => rules.xml
    # @return [String] Path to the output file
    def transpile_rules(sch_file, outpath = nil, force: false)
      # ensure the file exists. this will raise `Errno::ENOENT` if not
      File.stat(sch_file)

      outpath ||= begin
        dir = File.dirname(sch_file)
        fname = File.basename(sch_file, ".sch") + ".xsl"
        File.join(dir, fname)
      end

      if File.exist?(outpath) && !force
        raise Error, "Stylesheet #{outpath} already exists."
      end

      run("-s:#{sch_file}", "-xsl:#{schxslt2_path}", "-o:#{outpath}")
    end

    def validate(xml, stylesheet_path)
      report(xml, stylesheet_path)
        .xpath("//svrl:failed-assert | //svrl:successful-report", SVRL_NS)
        .map do |node|
          ValidationFailure.new(
            test_id: node["test_id"],
            test_expression: node["test"],
            location: node["location"],
            message: node.at_xpath("svrl:text")&.text&.strip&.gsub(/\s{2,}/, " "),
            level: node["flag"].to_sym,
            kind: (node.name == "failed-assert") ? :assert : :report
          )
        end
        .then { ValidationResults.new(it) }
    end

    # Given an XML document and a validation rules stylesheet, generate a report
    # to check if the rules passed.
    #
    # @param xml [String | Nokogiri::XML::Document] Document to validate
    # @param stylesheet_path [String] Path to the validation stylesheet on disk
    # @return [Nokogiri::XML::Document] SVRL report document
    def report(xml, stylesheet_path)
      # Ensure we're getting valid XML
      xml_doc = case xml
      in String => str
        Nokogiri.parse(str)
      in Nokogiri::XML::Document => doc
        doc
      end
      xml_string = xml_doc.to_xml

      # ensure the stylesheet file exists
      File.stat(stylesheet_path)

      xml_report = run("-s:-", "-xsl:#{stylesheet_path}", stdin_data: xml_string)

      Nokogiri.parse(xml_report)
    end

    private

    def run(*args, **kwargs)
      require "open3"

      saxon_lib_dirs = [
        File.join(saxon_home, "SaxonCCoreHE", "lib"),
        File.join(saxon_home, "SaxonCHE", "lib")
      ]

      env = {
        "LD_LIBRARY_PATH" => [*saxon_lib_dirs, ENV["LD_LIBRARY_PATH"]].compact.join(":")
      }

      saxon_cmd = [env, "#{saxon_home}/SaxonCHE/bin/Transform"].freeze

      command = saxon_cmd + args

      out, err, status = Open3.capture3(*command, **kwargs)

      unless status.success?
        raise Error, "Saxon failed: #{err}; cmd=#{command}"
      end

      out
    end
  end
end
