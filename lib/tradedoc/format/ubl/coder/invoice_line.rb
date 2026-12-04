module Tradedoc
  module Format
    module UBL
      module Coder
        class InvoiceLine
          def self.ruby_type
            Model::InvoiceLine
          end

          def self.dump(w, obj, as: "cac:InvoiceLine")
            w.add(as) do
              w.render(obj.id, as: "cbc:ID")
              w.render(obj.invoiced_quantity, as: "cbc:InvoicedQuantity")
              w.render(obj.total_excluding_tax, as: "LineExtensionAmount")
              w.render(obj.total_tax) do |total_tax|
                w.add("cac:TaxTotal") do
                  w.render(total_tax, as: "TotalTax")
                end
              end

              w.render(obj.product)
              w.render(obj.price)
            end
          end

          def self.parse(r)
            ruby_type.new.tap do |line|
              r.parse("cbc:ID", :String) { line.id = it }
              r.parse("cbc:InvoicedQuantity", :BigDecimal) { line.invoiced_quantity = it }
              r.parse("cbc:LineExtensionAmount", :Money) { line.total_excluding_tax = it }
              r.with_node("cac:TaxTotal") do
                r.parse("cbc:TotalTax", :Money) { line.total_tax = it }
              end
              r.parse("cac:Item", :Product) { line.product = it }
              r.parse("cac:Price", :Price) { line.price = it }
            end
          end
        end
      end
    end
  end
end
