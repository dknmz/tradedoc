module Tradedoc
  module Format
    module UBL
      module Coder
        class Delivery
          def self.ruby_type
            Model::Delivery
          end

          def self.dump(w, obj, as: "cac:Delivery")
            w.add(as) do
              w.render(obj.address, as: "DeliveryAddress")
              w.render(obj.requested_delivery_period, as: "RequestedDeliveryPeriod")
            end
          end

          def self.parse(r)
            ruby_type.new.tap do |obj|
              r.parse("cac:DeliveryAddress", :Address) { it.address = it }
              r.parse("cac:RequestedDeliveryPeriod", :Period) { it.requested_delivery_period = it }
            end
          end
        end
      end
    end
  end
end
