RSpec.describe("Order") do
  let(:model) do
    Tradedoc::Model::Order.new(
      business_process_id: "urn:fdc:peppol.eu:poacc:bis:ordering:3",
      specification_id: "urn:fdc:peppol.eu:poacc:trns:order:3",
      id: "ORD-1234",
      issue_date: Date.new(2026, 12, 4),
      note: "Request for parts",
      order_type_code: "220",
      currency: "EUR",
      validity_period: {
        end_date: Date.new(2027, 1, 10)
      },
      quote_id: "Q-9922",
      buyer: {
        name: "Purchasing Corp.",
        vat_number: "DK00001",
        legal_registration_id: "00001",
        address: {
          country: {iso_code: "DK"},
          city: "Copenhagen",
          postal_code: "2300",
          lines: ["Ørestads Boulevard 43F"]
        },
        electronic_address: {
          id: "1111111122",
          scheme: "9945"
        }
      },
      buyer_invoicee: {
        name: "Accounting",
        address: {
          country: {iso_code: "DK"},
          city: "Aarhus",
          postal_code: "8200",
          lines: ["Viborgvej 157B"]
        }
      },
      supplier: {
        name: "Acme GmbH",
        legal_registration_id: "X/00002",
        address: {
          country: {iso_code: "DE"},
          city: "Hamburg",
          postal_code: "20251",
          lines: ["Eppendorfer Landstraße 24"]
        },
        electronic_address: {
          id: "1111111122",
          scheme: "9945"
        }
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
        },
        consignee_name: "Receiving Department",
        contact: {
          name: "Barbara Mills",
          email: "babs@acme.test",
          phone: "+45 53 11 22 33"
        }
      },
      delivery_terms: {
        code: "DDP",
        special_terms: "Signature required"
      },
      lines: [
        {
          id: "1",
          product: {
            name: "ACME Anvil",
            description: "500kg anvil",
            seller_assigned_id: "ANV500",
            tax_category: {code: "S", tax_scheme: "VAT", rate_percent: 23.0}
          },
          quantity: {amount: 1.0, unit_code: "C62"},
          price: {
            net: Money.new(2438_21, "EUR"),
            base_quantity: {amount: 1.0, unit_code: "C62"}
          },
          total_excluding_tax: Money.new(2438_21, "EUR")
        }
      ]
    )
  end

  describe "UBL" do
    it "can render sample data to valid XML" do
      validate_schema(model.dump(:ubl), "spec/format/ubl/xsd/maindoc/UBL-Order-2.4.xsd")
    end

    it "can round-trip the test model" do
      dumped = model.dump(:ubl)
      parsed = Tradedoc.parse(dumped)

      expect(parsed).to(eq(model))
    end

    it "can parse a Peppol example" do
      sample_xml = File.read("spec/format/ubl/samples/Peppol-Order-3.7-Example.xml")
      Tradedoc.parse(sample_xml)
    end
  end
end
