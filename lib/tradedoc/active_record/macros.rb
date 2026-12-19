module Tradedoc
  module ActiveRecord
    module Macros
      def has_tradedoc(field, storage_format: nil, model_class: nil)
        model_class = case model_class
        in nil
          nil
        in Class => klass if klass < Tradedoc::Model::Base
          klass
        in Symbol => sym
          Tradedoc::Model.const_get(sym.to_s.camelize)
        in String => str
          Tradedoc::Model.const_get(str.camelize)
        end

        storage_format = case storage_format
        in nil
          nil
        in other
          Tradedoc.format_from(other)
        end

        attribute(field, :tradedoc, **{storage_format:, model_class:}.compact)
      end
    end
  end
end

ActiveSupport.on_load(:active_record) do
  ActiveRecord::Base.extend(Tradedoc::ActiveRecord::Macros)
end
