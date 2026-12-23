module Tradedoc
  module Code
    class PaymentMeansType
      class << self
        def all
          @values.values
        end

        def get(input)
          case input
          in String => code
            @values.values.detect { it.code == code }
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

          raise NotFoundError, "no payment means type could be found from '#{input}'"
        end

        def parse(input)
          get!(input)
        end

        private

        def register(code, id, label: nil)
          @values ||= {}
          if @values.key?(id)
            raise ArgumentError, "id '#{id}' already registered"
          end

          @values[id] = new(id:, code:, label:)
        end
      end

      attr_reader :id, :code, :label

      # @param id [Symbol] Our own internal identifier
      # @param code [String]
      #   UN/ECE 4461: https://unece.org/fileadmin/DAM/trade/untdid/d16b/tred/tred4461.htm
      # @param label [String] Optional user-friendly label.
      def initialize(id:, code:, label: nil)
        @id = id
        @code = code
        @label = label || id.to_s.tr("_", " ").capitalize
      end

      def key = id

      def value = code

      def to_h
        {id:, code:, label:}
      end

      def as_json
        code
      end

      def deconstruct_keys(keys)
        to_h
      end

      def hash
        to_h.hash
      end

      def ==(other)
        case other
        in PaymentMeansType => t
          t.hash == hash
        in String | Symbol => pattern
          self == self.class.get(pattern)
        in Hash => h
          to_h == h
        in _
          false
        end
      end

      def eql?(other)
        self == other
      end

      register "1", :instrument_not_defined
      register "2", :ach_credit, label: "ACH credit"
      register "3", :ach_debit, label: "ACH debit"
      register "8", :hold
      register "9", :national_clearing
      register "10", :cash
      register "20", :cheque
      register "30", :credit_transfer
      register "31", :debit_transfer
      register "42", :payment_to_bank_account
      register "48", :bank_card
      register "50", :postgiro
      register "52", :urgent_commercial_payment
      register "54", :credit_card
      register "55", :debit_card
      register "56", :bankgiro
      register "57", :standing_agreement
      register "58", :sepa_credit_transfer, label: "SEPA credit transfer"
      register "59", :sepa_direct_debit, label: "SEPA direct debit"
      register "68", :online_payment_service

      # From the docs:
      #   A code assigned within a code list to be used on an
      #   interim basis and as defined among trading partners
      #   until a precise code can be assigned to the code list.
      register "ZZZ", :mutually_defined
    end
  end
end
