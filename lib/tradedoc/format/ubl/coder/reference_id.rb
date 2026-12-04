module Tradedoc
  module Format
    module UBL
      module Coder
        class ReferenceID
          def self.dump(w, obj, as:)
            w.render(obj) do |value|
              w.add(as) do
                w.render(obj, as: "cbc:ID")
              end
            end
          end

          def self.parse(r)
            r.parse("cbc:ID", :String)
          end
        end
      end
    end
  end
end
