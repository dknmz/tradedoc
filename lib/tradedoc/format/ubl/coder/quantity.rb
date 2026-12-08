module Tradedoc
  module Format
    module UBL
      module Coder
        class Quantity
          def self.ruby_type
            Model::Quantity
          end

          def self.dump(w, obj, as:)
            w.render(obj.amount, as:, unitCode: obj.unit_code)
          end

          def self.parse(r)
            ruby_type.new.tap do |obj|
              r.parse("text()", :BigDecimal) { obj.amount = it }
              r.parse("@unitCode", :String) { obj.unit_code = it }
            end
          end
        end
      end
    end
  end
end
