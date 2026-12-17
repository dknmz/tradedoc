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

        This is often just "1" or "per unit".

        In cases where the the cost per individual item is tiny and
        buyers tend to buy many at once, suppliers may quote the price for
        a batch size e.g. per 100 or 1000 units.

        The unit itself may differ for consumable, e.g. "per metre" or "per foot"
        for network cables, or "per litre" for paint, etc.
      MD
    end
  end
end
