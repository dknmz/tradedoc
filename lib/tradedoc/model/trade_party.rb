module Tradedoc
  module Model
    # [BG-4]
    class TradeParty < Base
      has :name, String
      has :address, Address
      has :contact, Contact

      # [BT-63]
      has :vat_number, String

      has :legal_registration_id, String, description: <<~MD
        An identifier issued by an official registration such as the national
        tax or business authority to identify an individual or company.
        In some cases, this may be the same value as the VAT number.
      MD

      # [BT-34, BT-49]
      has :electronic_address, Identifier, description: <<~MD
        For e-invoicing and other electronic automated document processing,
        this is the address where documents are sent to for this trade party.
        In Peppol, this is known as the *Endpoint ID*.
      MD
    end
  end
end
