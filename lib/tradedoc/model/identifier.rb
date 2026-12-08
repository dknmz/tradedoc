module Tradedoc
  module Model
    # ISO 15000-5 "IdentifierType".
    # This pairs the ID value with the ID scheme which serves as a namespace.
    # A common example is tax. A value of `VAT` and scheme of `UN/ECE 5153`
    # clearly indicates that VAT in this context is a specific type from a list/scheme.
    class Identifier < Base
      has :id, String

      has :scheme, String
    end
  end
end
