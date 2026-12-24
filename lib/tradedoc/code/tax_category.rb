module Tradedoc
  module Code
    # UN/EDIFACT 5305 Duty or tax or fee category code
    # https://unece.org/fileadmin/DAM/trade/untdid/d16b/tred/tred5305.htm
    class TaxCategory < Base
      class << self
        private

        def register(edifact_id, id)
          super(id, edifact_id)
        end
      end

      def edifact_id
        value
      end

      register "A", :mixed_rate
      register "AA", :lower_rate
      register "AB", :exempt_for_resale
      register "AC", :not_due_now
      register "AD", :due_from_previous
      register "AE", :reverse_charge
      register "B", :transferred
      register "C", :duty_paid_by_supplier
      register "D", :travel_agent
      register "E", :exempt
      register "F", :second_hand_goods
      register "G", :free_export
      register "H", :higher_rate
      register "I", :works_of_art
      register "J", :collectables_and_antiques
      register "K", :eea_intra_community_exempt
      register "L", :canary_islands_general_indirect
      register "M", :ceuta_melilla
      register "O", :services_outside_scope
      register "S", :standard
      register "Z", :zero_rated
    end
  end
end
