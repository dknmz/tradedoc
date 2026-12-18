module Tradedoc
  module ActiveRecord
    class DocumentType < ::ActiveRecord::Type::Value
      attr_reader :storage_format, :model_class

      def type
        :tradedoc
      end

      # @param storage_format [Symbol | Module]
      #   Which format to use when serializing documents to store in the database.
      #   Defaults to UBL.
      # @param model_class [Class]
      #   Model to use when casting from a `Hash`
      #   Not required if casting from hashes won't be used.
      def initialize(storage_format: Tradedoc::Format::UBL, model_class: nil)
        @storage_format = storage_format
        @model_class = model_class
      end

      def cast(value)
        case value
        in nil
          nil
        in Tradedoc::Model::Base => model
          model
        in String | Nokogiri::XML::Document => xml
          Tradedoc.parse(xml)
        in Hash => attrs
          if model_class.nil?
            raise ArgumentError, "can't cast from Hash: the `model_class` option is not set"
          end

          model_class.new(**attrs)
        in other
          raise ArgumentError, "can't cast from '#{other.class}'"
        end
      end

      def serialize(value)
        return if value.nil?

        value.dump(storage_format).to_xml
      end

      def deserialize(value)
        return if value.nil?

        model = Tradedoc.parse(value)

        if model_class && model.class != model_class
          warn "deserialized as #{model.class} but expected #{model_class}"
        end

        model
      end

      # This is what allows detection to deep changes in model instances
      # e.g. doing `record.data_attr.buyer.name = "foo"; record.changed?`
      def changed_in_place?(raw_old_value, new_value)
        # if one is nil and the other isn't, something has changed
        if raw_old_value.nil? != new_value.nil?
          return true
        end

        deserialize(raw_old_value) != new_value
      end
    end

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

ActiveRecord::Type.register(:tradedoc, Tradedoc::ActiveRecord::DocumentType)

ActiveSupport.on_load(:active_record) do
  ActiveRecord::Base.extend(Tradedoc::ActiveRecord::Macros)
end
