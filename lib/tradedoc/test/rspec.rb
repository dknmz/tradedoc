require_relative "schematron_validation"

module Tradedoc
  module Test
    module SchematronValidation
      module RSpecMatchers
        extend RSpec::Matchers::DSL

        # The rules path can be sent as an argument or as the schematron metadata
        # Option 1: `it "is valid", schematron: "rules.xsl { expect(doc).to(be_valid) }"
        # Option 2: `it "is valid" { expect(doc).to(be_valid("rules.xsl")) }
        matcher :be_valid do |rules_path|
          match do |actual|
            if rules_path.nil? && RSpec.current_example.metadata[:schematron] in String => path
              rules_path = path
            end

            @rules_path = rules_path

            opts = {at_least_level: @min_level}.compact
            errors = schematron_errors(actual, rules_path, **opts)

            @actual = errors
            @actual == []
          end

          chain :with_minimum_level do |level|
            @min_level = level
          end

          failure_message do |_actual|
            lines = ["Expected the document to pass #{@rules_path} with no errors, but there were some:"]
            @actual.each do |failure|
              # remove braced URI literal namespaces. they're way too long
              location = failure.location.gsub(/Q\{[^}]+\}/, "")
              lines.push("  #{failure.message}")
              lines.push("    path: #{location}")
              lines.push("    test: #{failure.test_expression}")
            end
            lines.join("\n")
          end
        end
      end
    end
  end
end

RSpec.configure do |config|
  config.include(Tradedoc::Test::SchematronValidation, :schematron)
  config.include(Tradedoc::Test::SchematronValidation::RSpecMatchers, :schematron)

  config.before(:each, :schematron) do
    unless Tradedoc::Test::SchematronValidation.available?
      skip("Schematron is not available")
    end
  end
end
