module Tradedoc
  module Code
    # Both CII and UBL share the same document type list and codes.
    # If other formats use different codes, they can be added here to avoid
    # gnarly and verbose mapping when generating and parsing documents.
    class DocumentType < Base
      class << self
        def get(input)
          case input
          in String => cefact_id if cefact_id.match?(/^\d{3}/)
            @values.values.detect { it.cefact_id == cefact_id }
          in Symbol => id
            @values[id]
          in other
            raise "can't lookup by '#{other.class}'"
          end
        end

        private

        def register(cefact_id, key, label: nil)
          super(key, cefact_id, label:)
        end
      end

      attr_reader :label

      # @param id [Symbol] Our own identifier for the document type
      # @param cefact_id [String]
      #   Numeric code from UN/CEFACT: https://vocabulary.uncefact.org/DocumentCodeList
      # @param label [String] Optional user-friendly label
      def initialize(key, value, label: nil)
        super(key, value)

        @label = label || key.to_s.tr("_", " ").capitalize
      end

      def cefact_id
        value
      end

      # https://vocabulary.uncefact.org/DocumentCodeList
      register "326", :partial_invoice
      register "380", :commercial_invoice
      register "381", :credit_note
      register "383", :debit_note
      register "384", :corrected_invoice
      register "386", :prepayment_invoice
      register "389", :self_billed_invoice
      register "481", :remittance_advice
    end
  end
end
