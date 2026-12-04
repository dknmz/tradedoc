module Tradedoc
  module Format
    module UBL
      module Coder
        class Price
          def self.ruby_type
            Model::Price
          end

          def self.dump(w, obj, as: "cac:Price")
            w.add(as) do
              w.render(obj.net, as: "PriceAmount")
              w.render(obj.base_quantity, as: "cbc:BaseQuantity")
            end
          end

          def self.parse(r)
            ruby_type.new.tap do |price|
              r.parse("cbc:PriceAmount", :Money) { price.net = it }
              r.parse("cbc:BaseQuantity", :BigDecimal) { price.base_quantity = it }
            end
          end
        end
      end
    end
  end
end
