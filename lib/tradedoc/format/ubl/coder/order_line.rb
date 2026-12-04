module Tradedoc
  module Format
    module UBL
      module Coder
        class OrderLine
          def self.ruby_type
            Model::OrderLine
          end

          def self.dump(w, obj, as: "cac:OrderLine")
            w.add(as) do
              w.render(obj.note, as: "cbc:Note")
              w.add("cac:LineItem") do
                w.render(obj.id, as: "cbc:ID")
                w.render(obj.quantity, as: "cbc:Quantity")
                w.render(obj.total_excluding_tax, as: "LineExtensionAmount")
                w.render(obj.price)
                w.render(obj.product)
              end
            end
          end

          def self.parse(r)
            ruby_type.new.tap do |line|
              r.parse("cbc:ID", :String) { line.id = it }
              r.parse("cbc:LineExtensionAmount", :Money) { line.total_excluding_tax = it }
              r.parse("cac:Item", :Product) { line.product = it }
            end
          end
        end
      end
    end
  end
end
