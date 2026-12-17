module Tradedoc
  module Model
    class Order < Base
      is_document

      has :id, String
      has :uuid, String

      has :issue_date, Date
      has :note, String
      has :currency_code, String

      has :specification_id, String, description: <<~MD
        For Peppol, this is always `urn:fdc:peppol.eu:poacc:trns:order:3`
      MD

      has :business_process_id, String

      has :order_type_code, Code::OrderType, description: <<~MD
        Orders are typically a `220` "Order", but there are other types
        such as a blanket order, consignment, cross-docking, etc.
      MD

      has :sales_order_id, String, description: <<~MD
        An identifier of a referenced sales order, issued by the supplier
      MD

      has :quote_id, String, description: <<~MD
        Reference to the quote which is the basis for this order
      MD

      has :order_id, String

      has :customer_reference, String

      has :buyer, TradeParty

      has :supplier, TradeParty

      has :originator, TradeParty, description: <<~MD
        The person or org. unit that initiates the order
      MD

      has :delivery, Delivery

      has :monetary_total, MonetaryTotal

      has :payment_means, PaymentMeans

      has :validity_period, Period

      has_many :lines, OrderLine
      alias_method :line_items, :lines
    end
  end
end
