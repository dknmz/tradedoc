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
              w.add("cac:DeliveryParty") do
                w.render(obj.consignee_name) do |name|
                  w.add("cac:PartyName") do
                    w.render(name, as: "cbc:Name")
                  end
                end
                w.render(obj.contact, as: "cac:Contact")
              end
            end
          end

          def self.parse(r)
            ruby_type.new.tap do |obj|
              r.with_node("cac:DeliveryLocation") do
                r.parse("cac:Address", :Address) { obj.address = it }
              end
              r.parse("cac:RequestedDeliveryPeriod", :Period) { obj.requested_delivery_period = it }
              r.with_node("cac:DeliveryParty") do
                r.parse("cac:PartyName/cbc:Name", :String) { obj.consignee_name = it }
                r.parse("cac:Contact", :Contact) { obj.contact = it }
              end
            end
          end
        end
      end
    end
  end
end
