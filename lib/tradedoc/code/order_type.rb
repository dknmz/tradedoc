module Tradedoc
  module Code
    class OrderType
      class << self
        def all
          @values.values
        end

        def get(input)
          case input
          in String => uncl_id if uncl_id.match?(/\A[0-9]{3}\z/)
            @values.values.detect { it.uncl_id == uncl_id }
          in String => id_as_string if id_as_string.match?(/\A[a-z_]+\z/)
            get(id_as_string.to_sym)
          in Symbol => id
            @values[id]
          in other
            raise "can't lookup by '#{other.class}'"
          end
        end

        def get!(input)
          if (v = get(input))
            return v
          end

          raise NotFoundError, "no order type code could be found from '#{input}'"
        end

        def parse(input)
          get!(input)
        end

        private

        def register(uncl_id, id)
          @values ||= {}

          if @values.key?(id)
            raise ArgumentError, "id '#{id}' is already registered"
          end

          @values[id] = new(id:, uncl_id:)
        end
      end

      attr_reader :id, :uncl_id

      def initialize(id:, uncl_id:)
        @id = id
        @uncl_id = uncl_id
      end

      def key = id

      def value = uncl_id

      # Subset of UNCL1001 codes supported by Peppol
      # https://docs.peppol.eu/poacc/upgrade-3/codelist/UNCL1001_T01/
      register "105", :purchase_order
      register "220", :order
      register "221", :blanket_order
      register "226", :call_off_order
      register "227", :consignment_order
      register "402", :cross_docking_order
    end
  end
end
