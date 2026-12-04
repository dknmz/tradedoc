module Tradedoc
  module Model
    class OrderLine < Base
      has :id, String
      has :note, String

      has :name, String
      has :description, String

      has :quantity, BigDecimal

      has :product, Product

      has :price, Price

      has :total_excluding_tax, Money
    end
  end
end
