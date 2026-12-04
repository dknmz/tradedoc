module Tradedoc
  module Model
    class Delivery < Base
      has :address, Address
      has :requested_delivery_period, Period
      has :courier, TradeParty
      has :consignee_name, String
      has :contact, Contact
    end
  end
end
