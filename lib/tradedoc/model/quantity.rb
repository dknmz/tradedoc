module Tradedoc
  module Model
    class Quantity < Base
      # As of the 2021 revision there are 1640 codes making that a tough fit
      # for a predefined `Code` list. Many of these codes are things you'll never
      # see in e-invoicing anyway like "ohm circular-mil per foot" and "roentgen".
      has :unit_code, String, description: <<~MD
        Unit of measure code for an item on this line.
        [UNECERec20](https://docs.peppol.eu/poacc/billing/3.0/codelist/UNECERec20/).

        Most common units
        -----------------

        ### Subscriptions and time-based services
          * `ANN` - Year
          * `MON` - Month
          * `DAY` - Day
          * `WEE` - Week

        ### Whole physical goods

        These codes are all commonly used to indicate "each" with `C62` being the most popular.

          * `C62` - One item
          * `EA`  - Each
          * `H87` - Piece
          * `NAR` - Number of articles

        ### Space and time
          * `KMT` - Kilometre
          * `MTR` - Metre

        ### Other
          * `ZZ` - Mutually defined custom unit agreed between parties
      MD

      has :amount, BigDecimal
    end
  end
end
