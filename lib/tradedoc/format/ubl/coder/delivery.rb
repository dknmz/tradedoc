module Tradedoc
  module Format
    module UBL
      module Coder
        class Delivery
          def self.ruby_type
            Model::Delivery
          end

          def self.dump(w, obj, as: "Delivery")
            w.add("cac:#{as}") do
              w.add("DeliveryLocation") do
                w.render(obj.address, as: "Address")
              end
              w.render(obj.requested_delivery_period, as: "RequestedDeliveryPeriod")
            end
          end

          def self.parse(r)
            ruby_type.new.tap do |obj|
              r.with_node("cac:DeliveryLocation") do
                r.parse("cac:Address", :Address) { obj.address = it }
              end
              r.parse("cac:RequestedDeliveryPeriod", :Period) { obj.requested_delivery_period = it }
            end
          end
        end
      end
    end
  end
end
