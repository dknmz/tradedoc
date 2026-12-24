module Tradedoc
  module Code
    class PaymentMeansType < Base
      class << self
        private

        def register(value, key, label: nil)
          super(key, value, label:)
        end
      end

      # @param id [Symbol] Our own internal identifier
      # @param code [String]
      #   UN/ECE 4461: https://unece.org/fileadmin/DAM/trade/untdid/d16b/tred/tred4461.htm
      # @param label [String] Optional user-friendly label.
      def initialize(key, value, label: nil)
        super(key, value)

        @label = label || key.to_s.tr("_", " ").capitalize
      end

      def code
        value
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
