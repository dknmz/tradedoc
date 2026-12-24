module Tradedoc
  module Model
    class OrderLine < Base
      has :id, String
      has :note, String

      has :name, String
      has :description, String

      has :quantity, Quantity

      has :product, Product

      has :price, Price, description: <<~MD
        Net price for a given quantity of the product.

        In most cases the only required attribute is the `net`.
        If there are discounts, then speicy the `gross` and `discount` too.

        For parts and consumables, the `base_quantity` may be specified to
        indicate that the price is for more than one unit.
      MD

      # Note, line-level discounts are not implemented
      has :total_excluding_tax, Money, description: <<~MD
        `(quantity / price.base_quantity) * price.net_price`

        For example, say you're ordering some bolts and the supplier quotes the
        price as €12.50 per 100. You order 250 bolts.

        (250 / 100) * €12.50 = **€31.25**
      MD
    end
  end
end
