module Tradedoc
  module Format
    module CII
      module Coder
        class TradeParty
          VAT_TYPE = "VA"
          private_constant :VAT_TYPE

          def self.ruby_type
            Model::TradeParty
          end

          def self.dump(w, obj, as:)
            w.add(as) do
              w.render(obj.name, as: "Name")
              w.render(obj.legal_registration_id) do |id|
                w.add("ram:SpecifiedLegalOrganization") do
                  w.add("ram:ID", id)
                end
              end
              w.render(obj.contact, as: "ram:DefinedTradeContact")
              w.render(obj.address, as: "PostalTradeAddress")
              w.render(obj.electronic_address) do |addr|
                w.add("ram:URIUniversalCommunication") do
                  w.render(addr, as: "ram:URIID")
                end
              end
              w.render(obj.vat_number) do |vat_number|
                w.add("ram:SpecifiedTaxRegistration") do
                  w.add("ram:ID", vat_number, schemeID: VAT_TYPE)
                end
              end
            end
          end

          def self.parse(r)
            ruby_type.new.tap do |tp|
              r.parse("ram:Name", :String) { tp.name = it }
              r.parse("ram:SpecifiedLegalOrganization/ram:ID", :String) { tp.legal_registration_id = it }
              r.parse("ram:DefinedTradeContact", :Contact) { tp.contact = it }
              r.parse("ram:PostalTradeAddress", :Address) { tp.address = it }
              r.with_node("ram:URIUniversalCommunication") do
                r.parse("ram:URIID", :Identifier) { tp.electronic_address = it }
              end
              r.parse("ram:SpecifiedTaxRegistration/ram:ID[@schemeID='#{VAT_TYPE}']", :String) do
                tp.vat_number = it
              end
            end
          end
        end
      end
    end
  end
end
