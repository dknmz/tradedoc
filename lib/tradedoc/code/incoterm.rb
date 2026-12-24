module Tradedoc
  module Code
    class Incoterm < Base
      class << self
        private

        def register(value, key, description = nil)
          description = description&.strip&.gsub(/\n(?=[^\n])/, " ")

          super(key, value, description:)
        end
      end

      attr_reader :description

      def initialize(key, value, description: nil)
        super(key, value)

        @description = description
      end

      def code
        value
      end

      register "EXW", :ex_works, <<~MD
        The seller’s responsibility is to make the goods available for pickup at
        the warehouse or factory. From that point forward, the buyer assumes responsibility
        for all costs and risks.
        For most importers and exporters, this means working with a freight forwarder
        that arranges the entire shipment, starting at pickup from the factory.
      MD

      register "FCA", :free_carrier, <<~MD
        The seller is responsible for delivering the goods to the carrier at a named place,
        which is usually the terminal or a warehouse.
        Once the goods are handed over to the carrier, the risk transfers to the buyer.
      MD

      register "CPT", :carriage_paid_to, <<~MD
        The seller is responsible for the costs of transporting the goods to a named destination.
        Responsibility transfers to the buyer once the goods are delivered to the agreed-upon destination.
      MD

      register "CIP", :carriage_and_insurance_paid_to, <<~MD
        This incoterm is the same as CPT except that with CIP, the seller much also
        arrange and pay for insurance coverage in case of loss or damage to the goods
          during transit to the agreed-upon destination.
      MD

      register "DAP", :delivery_at_place, <<~MD
        The seller is responsible for arranging the entire shipment up to delivering
        the goods to a named place. Risk transfers to the buyer upon delivery.
        The seller is responsible for clearing goods for export but the buyer assumes
        responsibility for import customs duties, fees, and taxes.
      MD

      register "DPU", :delivered_at_place_unloaded, <<~MD
        The seller is responsible arranging the shipment and delivering the goods to a named place.
        They are also responsible for unloading them.
        Risk transfers to the buyer once the goods are unloaded.
      MD

      register "DDP", :delivery_duty_paid, <<~MD
        The seller is responsible for entire shipment, including customs clearance and fees,
        and delivering the goods to the buyer’s premises.
        This incoterm places the maximum responsibility on the seller.
      MD

      register "FAS", :free_alongside_ship, <<~MD
        The seller is responsible for picking up the goods at the factory,
        clearing them for export, and delivering them to a departure location,
        usually the ship loading dock.
        Risk transfers to the buyer when the goods are placed alongside the ship;
        they are responsible for the main leg of transit and every other step in delivery.
      MD

      register "FOB", :free_on_board, <<~MD
        The seller is responsible for packaging, pickup, and delivery of goods onto
        a vessel at the port of shipment.
        Liability transfers to the buyer once the goods are on board the vessell;
        the buyer is responsible for every other step of the journey.
      MD

      register "CFR", :cost_and_freight, <<~MD
        The seller is responsible for transportation to the port of origin and for
        loading the goods onto the vessel.
        They are also responsible for transportation to the destination port,
        but they are not liable for that portion of the journey.
        Instead, risk transfers to the buyer once the goods are loaded on board the vessel at the origin port.
      MD

      register "CIF", :cost_insurance_and_freight, <<~MD
        Similar to CFR, but the seller also arranges and pays for insurance coverage
        for the goods during transit to the port of destination.
      MD
    end
  end
end
