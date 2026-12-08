module Tradedoc
  module Model
    # [BG-4]
    class TradeParty < Base
      has :name, String
      has :address, Address
      has :contact, Contact

      # [BT-63]
      has :vat_number, String

      has :legal_registration_id, String

      # [BT-34, BT-49]
      has :electronic_address, Identifier
    end
  end
end
