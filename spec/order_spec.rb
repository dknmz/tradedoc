RSpec.describe("Order") do
  let(:model) do
    Tradedoc::Model::Order.new(
      id: "ORD-1234",
      issue_date: Date.new(2026, 12, 4),
      note: "Request for parts",
      order_type_code: "220",
      currency_code: "EUR",
      validity_period: {
        start_date: Date.new(2026, 12, 4),
        end_date: Date.new(2027, 1, 10)
      },
      quote_id: "Q-9922",
      buyer: {
        name: "Purchasing Corp.",
        vat_number: "DK00001",
        legal_registration_id: "00001"
      },
      supplier: {
        name: "Acme GmbH",
        vat_number: "DE00002",
        legal_registration_id: "X/00002"
      },
      delivery: {
        address: {
          country: {iso_code: "DK"},
          city: "København",
          postal_code: "2300",
          lines: ["Ørestads Boulevard 43B"]
        },
        requested_delivery_period: {
          start_date: Date.new(2027, 1, 1),
          end_date: Date.new(2027, 1, 10)
        }
      },
      lines: [
        {
          id: "1",
          product: {
            name: "ACME Anvil",
            description: "500kg anvil",
            seller_assigned_id: "ANV500",
            tax_category: {
              code: "S",
              tax_scheme: "VAT"
            }
          },
          price: {
            net: Money.new(1000, "EUR")
          },
          total_excluding_tax: Money.new(1000, "EUR")
        }
      ]
    )
  end

  describe "UBL" do
    it "can render sample data to valid XML" do
      validate_schema(model.dump(:ubl), "spec/format/ubl/xsd/maindoc/UBL-Order-2.4.xsd")
    end
  end
end
