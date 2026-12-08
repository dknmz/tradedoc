module Tradedoc
  module Format
    module UBL
      module Coder
        class BigDecimal
          def self.ruby_type
            ::BigDecimal
          end

          def self.dump(w, obj, as:, **opts)
            w.add(as, obj.to_s("F"), **opts)
          end

          def self.parse(r)
            ruby_type.interpret_loosely(r.text)
          end
        end
      end
    end
  end
end
