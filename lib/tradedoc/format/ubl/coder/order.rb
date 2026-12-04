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
              w.render(obj.business_process_id, as: "cbc:ProfileID")
              w.render(obj.id, as: "cbc:ID")
              w.render(obj.sales_order_id, as: "cbc:SalesOrderID")
              w.render(obj.uuid, as: "cbc:UUID")
              w.render(obj.issue_date, as: "IssueDate")
              w.render(obj.order_type_code&.uncl_id, as: "cbc:OrderTypeCode")
              w.render(obj.note, as: "cbc:Note")
              w.render(obj.currency&.iso_code, as: "cbc:DocumentCurrencyCode")
              w.render(obj.customer_reference, as: "cbc:CustomerReference")
              w.render(obj.validity_period, as: "ValidityPeriod")

              w.render(obj.quote_id) do |id|
                w.add("cac:QuotationDocumentReference") do
                  w.render(id, as: "cbc:ID")
                end
              end

              w.render(obj.order_id) do |id|
                w.add("cac:OrderDocumentReference") do
                  w.render(id, as: "cbc:ID")
                end
              end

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

              w.render(obj.buyer_invoicee) do |invoicee|
                w.add("cac:AccountingCustomerParty") do
                  w.render(invoicee)
                end
              end

              w.render(obj.delivery)
              w.render(obj.delivery_terms)

              w.render(obj.monetary_total, as: "cac:AnticipatedMonetaryTotal")
              w.render_list(obj.lines)
            end
          end

          def self.parse(r)
            ruby_type.new.tap do |inv|
              r.with_node("ord:Order") do
                r.parse("cbc:CustomizationID", :String) { inv.specification_id = it }
                r.parse("cbc:ProfileID", :String) { inv.business_process_id = it }
                r.parse("cbc:ID", :String) { inv.id = it }
                r.parse("cbc:SalesOrderID", :String) { inv.sales_order_id = it }
                r.parse("cbc:UUID", :String) { inv.uuid = it }
                r.parse("cbc:IssueDate", :Date) { inv.issue_date = it }
                r.parse("cbc:OrderTypeCode", :String) { inv.order_type_code = it }
                r.parse("cbc:Note", :String) { inv.note = it }
                r.parse("cbc:DocumentCurrencyCode", :String) { inv.currency = it }
                r.parse("cbc:CustomerReference", :String) { inv.customer_reference = it }
                r.parse("cac:ValidityPeriod", :Period) { inv.validity_period = it }
                r.parse("cac:QuotationDocumentReference/cbc:ID", :String) { inv.quote_id = it }
                r.parse("cac:OrderDocumentReference/cbc:ID", :String) { inv.order_id = it }
                r.parse("cac:BuyerCustomerParty", :TradeParty) { inv.buyer = it }
                r.parse("cac:SellerSupplierParty", :TradeParty) { inv.supplier = it }
                r.parse("cac:OriginatorCustomerParty", :TradeParty) { inv.originator = it }
                r.parse("cac:AccountingCustomerParty", :TradeParty) { inv.buyer_invoicee = it }
                r.parse("cac:Delivery", :Delivery) { inv.delivery = it }
                r.parse("cac:DeliveryTerms", :DeliveryTerms) { inv.delivery_terms = it }
                r.parse("cac:AnticipatedMonetaryTotal", :MonetaryTotal) { inv.monetary_total = it }
                r.parse_list("cac:OrderLine", :OrderLine) { inv.lines = it }
              end
            end
          end
        end
      end
    end
  end
end
