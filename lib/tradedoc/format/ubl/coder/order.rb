module Tradedoc
  module Format
    module UBL
      module Coder
        class Order
          NS = {
            "xmlns:ord" => "urn:oasis:names:specification:ubl:schema:xsd:Order-2",
            "xmlns:cac" => "urn:oasis:names:specification:ubl:schema:xsd:CommonAggregateComponents-2",
            "xmlns:cbc" => "urn:oasis:names:specification:ubl:schema:xsd:CommonBasicComponents-2"
          }.freeze
          private_constant :NS

          def self.namespaces
            NS
          end

          def self.ruby_type
            Model::Order
          end

          def self.can_parse?(xmldoc)
            xmldoc.root.namespace&.href == namespaces.fetch("xmlns:ord")
          end

          def self.dump(w, obj)
            w.add("ord:Order", namespaces) do
              w.render(obj.specification_id, as: "cbc:CustomizationID")
              w.render(obj.id, as: "cbc:ID")
              w.render(obj.sales_order_id, as: "cbc:SalesOrderID")
              w.render(obj.uuid, as: "cbc:UUID")
              w.render(obj.issue_date, as: "IssueDate")
              w.render(obj.order_type_code&.uncl_id, as: "cbc:OrderTypeCode")
              w.render(obj.note, as: "cbc:Note")
              w.render(obj.currency_code, as: "cbc:DocumentCurrencyCode")

              w.render(obj.customer_reference, as: "cbc:CustomerReference")

              w.render(obj.validity_period, as: "ValidityPeriod")

              w.render(obj.quote_id, ReferenceID, as: "cac:QuotationDocumentReference")
              w.render(obj.order_id, ReferenceID, as: "cac:OrderDocumentReference")

              w.render(obj.buyer) do |buyer|
                w.add("cac:BuyerCustomerParty") do
                  w.render(buyer)
                end
              end

              w.render(obj.supplier) do |supplier|
                w.add("cac:SellerSupplierParty") do
                  w.render(supplier)
                end
              end

              w.render(obj.originator) do |originator|
                w.add("cac:OriginatorCustomerParty") do
                  w.render(originator)
                end
              end

              w.render(obj.delivery)

              w.render(obj.monetary_total, as: "cac:AnticipatedMonetaryTotal")
              w.render_list(obj.lines)
            end
          end

          def self.parse(r)
            ruby_type.new.tap do |obj|
            end
          end
        end
      end
    end
  end
end
