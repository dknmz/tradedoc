module Tradedoc
  module Model
    # [BG-29]
    # The price of the invoiced item, including the net price, base quantity,
    # and any price discount from the gross price.
    class Price < Base
      # [BT-146]
      has :net, Money, description: "Gross amount less any discounts"

      # [BT-147]
      has :discount, Money, description: "Discount applied to the gross. Included in net calculation."

      # [BT-148]
      has :gross, Money, description: "Price before any discounts"

      # [BT-149]
      has :base_quantity, Quantity, description: <<~MD
        The quantity to which the price applies.
        For example, the price may be per 100 units, per day, etc.
      MD
    end
  end
end
