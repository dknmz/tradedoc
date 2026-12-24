module Tradedoc
  module Code
    class Base
      class << self
        def all
          @values.values
        end

        def get(input)
          case input
          in String => value
            @values.values.detect { it.value == value }
          in Symbol => key
            @values[key]
          in other
            raise ArgumentError, "can't lookup by '#{other.class}'"
          end
        end

        def get!(input)
          if (val = get(input))
            return val
          end

          raise NotFoundError, "no code found for '#{input}'"
        end

        def parse(input)
          get!(input)
        end

        def to_h
          all.to_h { [it.key, it.value] }
        end

        private

        def register(key, *args, **kwargs)
          @values ||= {}

          if @values.key?(key)
            raise ArgumentError, "'#{key}' is already registered"
          end

          @values[key] = new(key, *args, **kwargs).freeze
        end
      end

      attr_reader :key, :value

      def initialize(key, value)
        unless key.is_a?(Symbol)
          raise ArgumentError, "key must be a Symbol"
        end

        @key = key
        @value = value
      end

      def as_json
        value
      end

      def hash
        value.hash
      end

      def ==(other)
        case other
        in nil
          false
        in ^(self.class) => t
          t.hash == hash
        in Symbol => sym
          key == sym
        in String => pattern
          self == self.class.get(pattern)
        in other
          self == get(other)
        end
      end

      def eql?(other)
        self == other
      end
    end
  end
end
