module Tradedoc
  module Format
    module UBL
      module Coder
        class TaxCategory
          def self.ruby_type
            Model::TaxCategory
          end

          def self.dump(w, obj, as: "cac:TaxCategory")
            w.add(as) do
              w.render(obj.code.edifact_id, as: "cbc:ID")
              w.render(obj.rate_percent, as: "cbc:Percent")
              w.render(obj.exemption_reason_code, as: "cbc:TaxExemptionReasonCode")
              w.render(obj.exemption_reason, as: "cbc:TaxExemptionReason")
              w.render(obj.tax_scheme, ReferenceID, as: "cac:TaxScheme")
            end
          end

          def self.parse(r)
            ruby_type.new.tap do |cat|
              r.parse("cbc:ID", :String) { cat.code = it }
              r.parse("cbc:Percent", :BigDecimal) { cat.rate_percent = it }
              r.parse("cbc:TaxExemptionReason", :String) { cat.exemption_reason = it }
              r.parse("cbc:TaxExemptionReasonCode", :String) { cat.exemption_reason_code = it }
              r.parse("cac:TaxScheme", ReferenceID) { cat.tax_scheme = it }
            end
          end
        end
      end
    end
  end
end
