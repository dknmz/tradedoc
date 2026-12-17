module Tradedoc
  module Model
    # [BG-31]
    # Known in UBL as an `Item`, this is any product or item that can be traded.
    # Includes things like the description, colour, product code, catalogue code, weights, etc.
    class Product < Base
      # [BT-153] Required
      has :name, String

      # [BT-154]
      has :description, String, description: <<~MD
        An optional and more detailed description than the name.
      MD

      has :seller_assigned_id, String, description: <<~MD
        An ID assigned by the seller such as their product code, SKU, part number
      MD

      has :tax_category, TaxCategory
    end
  end
end
