module Tradedoc
  module Code
    class OrderType < Base
      class << self
        private

        def register(value, key)
          super(key, value)
        end
      end

      def uncl_id
        value
      end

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
