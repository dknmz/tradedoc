module Tradedoc
  module Model
    class Order < Base
      is_document

      has :id, String, description: "Buyer's purchase order number"
      has :uuid, String

      has :issue_date, Date
      has :note, String
      has :currency, Money::Currency

      has :specification_id, String
      has :business_process_id, String

      has :order_type_code, Code::OrderType

      has :sales_order_id, String,
        description: "An identifier of a referenced sales order, issued by the supplier"

      has :quote_id, String,
        description: "An identifier of a referenced sales order, issued by the supplier"

      has :order_id, String, description: <<~MD
        If this order is a replacement or response to a rejected order, this
        is the ID of that original order.
      MD

      has :customer_reference, String, description: <<~MD
        Who ordered the products/services.
        Example being the name of the person ordering, employee number or a code
        identifying this person or department/group.
        Also known as "Buyer reference", and should also be sent in the corresponding invoice.
      MD

      has :buyer, TradeParty, description: "The legal entity placing the order."

      has :buyer_invoicee, TradeParty, description: "Who gets the invoice."

      has :supplier, TradeParty

      has :originator, TradeParty,
        description: "The person or org. unit that originated this order."

      has :delivery, Delivery

      has :delivery_terms, DeliveryTerms

      has :monetary_total, MonetaryTotal,
        description: "Also known as the *anticipated* or *expected* totals."

      has :payment_means, PaymentMeans

      has :validity_period, Period

      has_many :lines, OrderLine
      alias_method :line_items, :lines
    end
  end
end
