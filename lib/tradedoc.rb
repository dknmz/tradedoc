# frozen_string_literal: true

require "bigdecimal"
require "nokogiri"
require "money"

module Tradedoc
  Error = Class.new(StandardError)
  ParseError = Class.new(Error)
  EmptyDocumentError = Class.new(ParseError)
  UnknownDocumentError = Class.new(ParseError)
end

# no dependencies
require_relative "tradedoc/version"
require_relative "tradedoc/xml"
require_relative "tradedoc/code"

# may have dependencies and order may matter
require_relative "tradedoc/format"
require_relative "tradedoc/model"

require_relative "tradedoc/schematron"

module Tradedoc
  # List of formats supports for reading and writing documents
  #
  # @return [Set<Module>]
  def self.formats
    Set[
      Format::APEH,
      Format::CII,
      Format::FacturaE,
      Format::FatturaPA,
      Format::ISDOC,
      Format::KSEF,
      Format::MyData,
      Format::NAV,
      Format::UBL,
      Format::ZugferdV1
    ]
  end

  # List of all possible file extensions that may be parsable by a format in this library
  #
  # @return [Set<String>]
  def self.file_extensions
    formats.reduce(Set[]) { |memo, fmt| memo + fmt.file_extensions }
  end

  # Detect the format and document type of a given source
  #
  # @return [Array<Module, Class>]
  def self.detect(source)
    xml = xml_from(source)
    formats.each do |fmt|
      if (dt = fmt.detect_document_coder(xml))
        return [fmt, dt]
      end
    end

    nil
  end

  # Given an XML document or XML string, detect the format, document type, and
  # parse it into a model.
  #
  # When the source can't be parsed, an error is raised indicating the reason.
  #
  # @param source [Nokogiri::XML::Document | String]
  # @return [Object]
  def self.parse(source)
    xml = xml_from(source)

    # Nokogiri will parse invalid XML into an `Document` with no children
    # e.g. `Nokogiri.parse("foo").to_xml => `<?xml version="1.0"?>\n"
    if xml.children.none?
      raise EmptyDocumentError, "Invalid or empty XML document"
    end

    if detect(xml) in [fmt, coder]
      return fmt.parse(xml, coder:)
    end

    raise UnknownDocumentError, "Could not find a matching format or coder."
  end

  # Get a format by a flexible source selector
  #
  # @param source [Symbol | String | Module]
  # @return [Module]
  def self.format_from(source)
    case source
    in Module => m if formats.include?(m)
      m
    in String | Symbol => name
      name = name.to_s
      formats.detect { it.label.casecmp?(name) || it.name.split("::").last.casecmp?(name) }
    end
  end

  # @param source [String | Nokogiri::XML::Document]
  # @return [Nokogiri::XML::Document]
  def self.xml_from(source)
    case source
    in Nokogiri::XML::Document => doc
      doc
    in String => str
      Nokogiri::XML.parse(str)
    in nil
      Nokogiri::XML::Document.new
    end
  end
end
