module Tradedoc
  module Format
    module CII
      module Coder
        class Identifier
          def self.ruby_type
            Model::Identifier
          end

          def self.dump(w, obj, as:)
            w.render(obj.id, as:, schemeID: obj.scheme)
          end

          def self.parse(r)
            ruby_type.new.tap do |obj|
              r.parse("text()", :String) { obj.id = it }
              r.parse("@schemeID", :String) { obj.scheme = it }
            end
          end
        end
      end
    end
  end
end
