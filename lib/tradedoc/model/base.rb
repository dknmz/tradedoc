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
      Element = Data.define(:name, :type, :many, :description) do
        def ivar_name
          :"@#{name}"
        end

        def many?
          many
        end

        def collection?
          many?
        end

        def empty_value
          if collection?
            []
          elsif type < Base
            type.new
          end
        end
      end

      module Serialization
        def dump(to_format)
          fmt = Tradedoc.format_from(to_format)
          fmt.dump(self)
        end
      end

      module SerializationRefinements
        refine Money::Currency do
          def as_json
            iso_code
          end
        end

        refine Money do
          def as_json
            {currency: currency.as_json, fractional:}
          end
        end
      end

      using SerializationRefinements

      class << self
        def is_document
          include(Serialization)
        end

        def has(name, type, description: nil)
          el = def_element(name, type, false, description:)
          ivar_name = el.ivar_name

          define_method(name) { instance_variable_get(ivar_name) }

          define_method("#{name}=") do |value|
            value_to_write = self.class.coerce_for(name, value)
            instance_variable_set(ivar_name, value_to_write)
          end
        end

        def has_many(name, type, description: nil)
          el = def_element(name, type, true, description:)
          ivar_name = el.ivar_name

          define_method(name) { instance_variable_get(ivar_name) }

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

        def empty?(value)
          case value
          in nil
            true
          in Array => arr
            arr.empty? || arr.all? { empty?(it) }
          in object if object.respond_to?(:empty?)
            object.empty?
          in other
            false
          end
        end

        private

        # Define an element and return its instance variable storage name
        def def_element(name, type, many, description: nil)
          if elements.key?(name)
            raise ArgumentError, "attribute '#{name}' is already defined on #{self}"
          end

          description = description&.strip

          elements[name] = Element.new(name:, type:, many:, description:)
        end
      end

      def initialize(**attrs)
        initialize_defaults!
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

      # Creates a copy of the current object and then does a deep merge/update
      # with the values from the given input Hash or model instance.
      #
      # For example, with an invoice you could update only the supplier's name and city
      # with a single Hash input:
      #
      #   doc.update(supplier: {
      #     name: "New Name",
      #     address: {city: "New City"}
      #   })
      #
      # @param other [Hash | Tradedoc::Model::Base]
      # @return [Object] A copy of the current object with updated attributes
      def deep_merge(other)
        dup.tap do |new_obj|
          other.to_h.each do |key, value|
            new_obj[key] = if value.nil?
              new_obj.class.elements[key].empty_value
            elsif (current_value = new_obj[key]).respond_to?(:deep_merge)
              current_value.deep_merge(value)
            else
              value
            end
          end
        end
      end

      # Get a hash of attributes as a key/value pair.
      # @return [Hash<Symbol, Object>]
      def attributes
        self.class.elements.keys.each_with_object({}) do |k, h|
          value = self[k]

          unless self.class.empty?(value)
            h[k] = value
          end
        end
      end

      # Get all non-empty attributes as a hash.
      # Recursively converts descendant types to hashes using their own `to_h`
      # if available, otherwise uses the value, whatever that may be.
      #
      # @return [Hash]
      def to_h
        attributes.each_with_object({}) do |(k, v), h|
          h[k] = case v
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

      # Get the model and all descendant types as JSON-compatible values i.e.
      # no complex Ruby types. Only array, hash, numeric, string, and nil.
      #
      # @return [Hash]
      def as_json
        attributes.each_with_object({}) do |(k, v), h|
          h[k] = case v
          in Array => arr
            arr.map do |item|
              item.respond_to?(:as_json) ? item.as_json : item.to_s
            end
          in obj if obj.respond_to?(:as_json)
            obj.as_json
          in other
            other.to_s
          end
        end
      end

      def empty?
        attributes.none?
      end

      def ==(other)
        case other
        in nil
          false
        in Hash
          to_h == other
        in obj if obj.respond_to?(:to_h)
          to_h == other.to_h
        in _
          false
        end
      end

      def hash
        to_h.hash
      end

      def eql?(other)
        to_h == other
      end

      def deconstruct_keys(keys)
        self.class.elements.keys.intersection(keys).to_h { |key| [key, self[key]] }
      end

      private

      def initialize_defaults!
        self.class.elements.each do |key, el|
          # We want to initialize collections and model objects so they can be
          # used directly by parsers and callers without having to manually
          # initialize them. e.g. be able to do `MyModel.new.lines.push(1)` or
          # `MyModel.new.contact.email = "user@example.com"`
          unless (empty_value = el.empty_value).nil?
            self[key] = empty_value
          end
        end
      end

      def value_defined?(attr)
        ivar_name = self.class.element(attr).ivar_name
        instance_variable_defined?(ivar_name)
      end

      # Raise an error if the given element isn't defined on this model.
      def ensure_element!(name)
        _ = self.class.element(name)
      end

      # Ruby 4.0 features to list which vars should be included in an inspection.
      # Avoid inspecting all the initialized-but-empty models and collections.
      def instance_variables_to_inspect
        self.class.elements.keys.filter_map do |key|
          next if self.class.empty?(self[key])

          :"@#{key}"
        end
      end
    end
  end
end
