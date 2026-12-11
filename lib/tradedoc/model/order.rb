module Tradedoc
  module Model
    class Order < Base
      is_document

      has :id, String
      has :uuid, String

      has :issue_date, Date
      has :note, String
      has :currency_code, String

      has :specification_id, String
      has :business_process_id, String

      has :order_type_code, Code::OrderType

      # An identifier of a referenced sales order, issued by the supplier
      has :sales_order_id, String

      # Reference to the quote which is the basis for this order
      has :quote_id, String

      has :order_id, String

      has :customer_reference, String

      has :buyer, TradeParty

      has :supplier, TradeParty

      # The person or org. unit that initiates the order
      has :originator, TradeParty

      has :delivery, Delivery

      has :monetary_total, MonetaryTotal

      has :payment_means, PaymentMeans

      has :validity_period, Period

      has_many :lines, OrderLine
      alias_method :line_items, :lines
    end
  end
end
