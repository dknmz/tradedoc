module Tradedoc
  module Model
    # Provides a simple interface for models where you can define the attributes it has
    # and the correct types for each, and providing some simple coercion.
    #
    # @example
    #   class DocumentLine < Base
    #     has :id, String
    #     has :amount, Money
    #   end
    #
    #   class Document < Base
    #     has :id, String
    #     has :issue_date, Date
    #     has_many :lines, Line
    #   end
    class Base
      Element = Data.define(:name, :type, :many)

      module Serialization
        def dump(to_format)
          fmt = Tradedoc.format_from(to_format)
          fmt.dump(self)
        end
      end

      class << self
        def is_document
          include(Serialization)
        end

        def has(name, type)
          def_element(name, type, false)

          ivar_name = :"@#{name}"

          define_method(name) { instance_variable_get(ivar_name) }

          define_method("#{name}=") do |value|
            value_to_write = self.class.coerce_for(name, value)
            instance_variable_set(ivar_name, value_to_write)
          end
        end

        def has_many(name, type, default: -> { [] })
          def_element(name, type, true)

          ivar_name = :"@#{name}"

          define_method(name) do
            unless instance_variable_defined?(ivar_name)
              instance_variable_set(ivar_name, default.call)
            end

            instance_variable_get(ivar_name)
          end

          define_method("#{name}=") do |values|
            unless values in Enumerable
              raise ArgumentError, "type '#{values.class}' is not Enumerable"
            end

            value_to_write = values.map { |value| self.class.coerce_for(name, value) }
            instance_variable_set(ivar_name, value_to_write)
          end
        end

        def inherited(subclass)
          subclass.inherit_elements(elements)
          super
        end

        def elements
          @elements ||= {}
        end

        # Get the element metadata for the given attribute name
        #
        # @param name [String | Symbol]
        # @return [Element]
        def element(name)
          elements.fetch(name.to_sym)
        rescue KeyError
          raise Error, "'#{name}' is not an attribute on #{self}"
        end

        def inherit_elements(other)
          @elements ||= {}
          @elements = @elements.merge(other)
        end

        def coerce_for(element_name, value)
          proper_type = elements.fetch(element_name).type

          case value
          in ^proper_type | nil => as_is
            as_is
          in other
            if proper_type < Base && other.is_a?(Hash)
              proper_type.new(**other)
            elsif proper_type.respond_to?(:parse)
              proper_type.parse(other)
            elsif proper_type.respond_to?(:new)
              proper_type.new(other)
            elsif (m = Kernel.method(:"#{proper_type}"))
              # uncommon constructors like `BigDecimal("1.2")` or `Integer("1")`
              m.call(other)
            else
              raise "don't know how to coerce #{other.class} to #{proper_type}"
            end
          end
        end

        private

        # Define an element and return its instance variable storage name
        def def_element(name, type, many)
          if elements.key?(name)
            raise ArgumentError, "attribute '#{name}' is already defined on #{self}"
          end

          elements[name] = Element.new(name:, type:, many:)
        end
      end

      def initialize(**attrs)
        attrs.each { |key, value| self[key] = value }
      end

      # Get an attribute value by name.
      #
      # @param attr [String | Symbol]
      def [](attr)
        ensure_element!(attr)

        public_send(attr)
      end

      # Set an attribute value by name.
      #
      # @param attr [String | Symbol]
      # @param value [Object]
      def []=(attr, value)
        ensure_element!(attr)

        public_send("#{attr}=", value)
      end

      def merge(other)
        to_h.deep_merge(other.to_h)
      end

      def to_h
        self.class.elements.keys.each_with_object({}) do |k, h|
          h[k] = case self[k]
          in nil
            nil
          in Array => arr
            arr.map do |item|
              item.respond_to?(:to_h) ? item.to_h : item
            end
          in obj if obj.respond_to?(:to_h)
            obj.to_h
          in other
            other
          end
        end
      end

      def ==(other)
        case other
        in nil
          false
        in Hash
          to_h == other
        in obj if obj.respond_to?(:to_h)
          to_h == other.to_h
        in unmatched
          raise "can't compare #{self.class.name} to #{unmatched}"
        end
      end

      def hash
        to_h.hash
      end

      def eql?(other)
        to_h == other
      end

      def deconstruct_keys(keys)
        to_h.slice(*keys)
      end

      # Raise an error if the given element isn't defined on this model.
      def ensure_element!(name)
        _ = self.class.element(name)
      end
    end
  end
end
