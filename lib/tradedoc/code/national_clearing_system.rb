module Tradedoc
  module Code
    # Most bank accounts aside from IBAN will have two components: account number + clearing ID
    # For example in the US, the clearing ID is the routing number.
    #
    # For CII/CEFACT, each type gets mapped to an XML element name. Though this is technically
    # "not the right" place for this, it's less bad than defining a list and then a mapping separately.
    #
    # This list comes from ISO-20022 `ExternalClearingSystemIdentificationCode`
    class NationalClearingSystem < Base
      class << self
        def find_by_iso_code(input)
          all.detect { it.value == input }
        end

        def find_by_cefact_id(cefact_id)
          all.detect { it.cefact_id == cefact_id }
        end

        def parse(input)
          if (v = find_by_iso_code(input))
            return v
          end

          raise "couldn't parse '#{input}' to a clearing code"
        end

        private

        def register(iso_code, cefact_id, label: nil, key: nil)
          key ||= generate_key_from(cefact_id)

          super(key, iso_code, cefact_id:, label:)
        end

        def generate_key_from(input)
          input = input.sub(/ID$/, "_id")
          input = input.gsub(/(?<=[a-z])([A-Z])/) { "_" + it }
          input.downcase.to_sym
        end
      end

      attr_reader :cefact_id, :label

      def initialize(key, value, cefact_id:, label: nil)
        super(key, value)

        @cefact_id = cefact_id
        @label = label
      end

      def iso_code
        value
      end

      register "CUID", "ChipsUniversalID"

      register "ATBLZ", "AustralianBankleitzahlID"
      register "AUBSB", "AustralianBSBID"
      register "CACPA", "CanadianPaymentsAssociationID"
      register "CHBCC", "SwissBCID"
      register "CHSIC", "SICID"
      register "DEBLZ", "GermanBankleitzahlID"
      register "ESNCC", "SpanishDomesticInterbankingID"
      register "GBDSC", "UKSortCodeID", key: :uk_sort_code_id
      register "GRBIC", "HellenicBankID"
      register "HKNCC", "HongKongBankID"
      register "IENCC", "IrishNSCID"
      register "INFSC", "IndianFinancialSystemID"
      register "ITNCC", "ItalianDomesticID"
      register "JPZGN", "JapanFinancialInstitutionCommonID"
      register "NZRSA", "NewZealandNCCID"
      register "PLKNR", "PolishNationalClearingID"
      register "PTNCC", "PortugueseNCCID"
      register "RUCBC", "RussianCentralBankID"
      register "USABA", "FedwireRoutingNumberID"
      register "USPID", "CHIPSParticipantID", key: :chips_participant_id
      register "ZANCC", "SouthAfricanNCCID"
    end
  end
end
