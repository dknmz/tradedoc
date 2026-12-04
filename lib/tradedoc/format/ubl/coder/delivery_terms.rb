module Tradedoc
  module Format
    module UBL
      module Coder
        class DeliveryTerms
          def self.ruby_type
            ::Tradedoc::Model::DeliveryTerms
          end

          def self.dump(w, obj, as: "DeliveryTerms")
            w.add("cac:#{as}") do
              w.render(obj.code&.code, as: "cbc:ID")
              w.render(obj.special_terms, as: "cbc:SpecialTerms")
            end
          end

          def self.parse(r)
            ruby_type.new.tap do |obj|
              r.parse("cbc:ID", :String) { obj.code = it }
              r.parse("cbc:SpecialTerms", :String) { obj.special_terms = it }
            end
          end
        end
      end
    end
  end
end
