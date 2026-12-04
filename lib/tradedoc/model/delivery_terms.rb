module Tradedoc
  module Model
    class DeliveryTerms < Base
      has :code, Code::Incoterm, description: <<~MD
        Incoterm describing the contractual arrangement of a delivery.
        `DAP` "Delivery at Place" is a common code for delivery to the given address.
      MD

      has :special_terms, String
    end
  end
end
