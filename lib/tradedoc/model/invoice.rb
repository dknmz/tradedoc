module Tradedoc
  module Model
    class Invoice < Base
      is_document

      # [BT-1]
      has :invoice_number, String

      # [BT-2]
      has :issue_date, Date

      # [BT-3]
      has :invoice_type_code, String

      # [BT-5]
      has :currency, Money::Currency

      # [BT-9]
      has :due_date, Date

      # [BT-10] Identifier created by the buyer for internal routing e.g. cost centre
      #   If you're looking for a PO number, see BT-13
      has :buyer_reference, String, description: <<~MD
        Identifier created by the buyer for internal routing e.g. cost centre.
        This is *not* the purchase order number.
      MD

      # [BT-13]
      has :purchase_order_number, String, description: <<~MD
        Description created by the buyer for three-way matching
      MD

      # [BT-22]
      has :note, String

      # [BT-24]
      has :specification_id, String, description: <<~MD
        Identifier for the set of rules, content, conformity, etc.
        The standard seen for EU invoice is `urn:cen.eu:en16931:2017`
      MD

      # [BT-23]
      has :business_process_id, String, description: <<~MD
        For Peppol this is always `urn:fdc:peppol.eu:2017:poacc:billing:01:1.0`
      MD

      # [BG-5]
      has :invoice_period, Period

      # [BG-7]
      has :supplier, TradeParty

      # [BG-10]
      has :buyer, TradeParty

      # [BG-17]
      has_many :payment_means, PaymentMeans

      # [BG-22]
      has :monetary_total, MonetaryTotal

      # [BG-25]
      has_many :lines, InvoiceLine
      alias_method :line_items, :lines
    end
  end
end
