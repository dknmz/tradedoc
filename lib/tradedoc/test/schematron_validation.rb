module Tradedoc
  module Test
    module SchematronValidation
      # @param min_level [String | Symbol] Minimum level to consider as an error
      #   `:error` is a good default. `:warning` often flags issues that may contradict
      #   what the schema itself allows and it's not clearly a problem.
      # @param rules_stylesheet_path [String]
      #   When the path is not absolute, it's assumed to be in the Schematron home dir under `rules`
      #   If no suffix is given and the file doesn't exist, adding .xsl is attempted.
      #   e.g. `invoice` gets resolved to `vendor/schematron/rules/invoice.xsl`
      def schematron_errors(xml_doc, rules_stylesheet_path, at_least_level: :error)
        rules_stylesheet_path = if (path = Pathname.new(rules_stylesheet_path)).absolute?
          path
        else
          File.join(schematron.rules_dir, path)
        end

        if !File.exist?(rules_stylesheet_path)
          with_xsl_ext = "#{rules_stylesheet_path}.xsl"

          if File.exist?(with_xsl_ext)
            rules_stylesheet_path = with_xsl_ext
          end
        end

        # Ensure the rules stylesheet exists. This produces better errors than Saxon.
        File.stat(rules_stylesheet_path)

        results = schematron.validate(xml_doc, rules_stylesheet_path)
        results.level_gteq(at_least_level)
      end

      extend self

      def schematron
        @schematron ||= Tradedoc::Schematron.new
      end

      def available?
        if defined?(@available)
          @available
        else
          @available = schematron.available?
        end
      end
    end
  end
end
