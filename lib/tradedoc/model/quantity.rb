module Tradedoc
  module Model
    class Quantity < Base
      # Unit of measure code for an item on this line. UNECERec20
      # https://docs.peppol.eu/poacc/billing/3.0/codelist/UNECERec20/
      # The most common codes are `C62` for "one" and `EA` for "each".
      has :unit_code, String

      has :amount, BigDecimal
    end
  end
end
