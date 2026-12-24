RSpec.describe(Tradedoc::Model::Base) do
  before do
    stub_const("Foo::Address", Class.new(described_class) do
      has :city, String
      has :country_code, String
    end)

    stub_const("Foo::Line", Class.new(described_class) do
      has :id, String
      has :name, String
      has :quantity, Integer
      has :price, Money
    end)

    stub_const("Foo::Company", Class.new(described_class) do
      has :id, String
      has :name, String
      has :billing_address, Foo::Address
      has :mailing_address, Foo::Address
      has_many :lines, Foo::Line
    end)
  end

  let(:sample_object) do
    Foo::Company.new(
      name: "Acme",
      billing_address: {
        city: "Corpville",
        country_code: "GB"
      },
      lines: [
        {id: "1", name: "Line 1", quantity: 10, price: Money.new(12345, "EUR")}
      ]
    )
  end

  describe "#attributes" do
    subject(:result) { sample_object.attributes }

    it "returns a Hash of element names and values" do
      result.each do |k, v|
        expect(k).to(be_a(Symbol))
        expect(v).not_to(be_nil)
      end
    end
  end

  describe "#deep_merge" do
    subject(:result) { sample_object.deep_merge(other) }

    context "when updating a single attribute" do
      let(:other) { {name: "Acme Inc."} }

      it "updates that attribute" do
        expect(result.name).to(eq("Acme Inc."))
      end

      it "doesn't touch other attributes" do
        expect(result.billing_address).to(eq(sample_object.billing_address))
      end
    end

    context "when setting a previously unset scalar value" do
      let(:other) { {id: "1234"} }

      it "updates the attribute" do
        expect(result.id).to(eq("1234"))
      end

      it "doesn't touch other attributes" do
        expect(result.billing_address).to(eq(sample_object.billing_address))
      end
    end

    context "when setting attributes on previously set and not-set complex types" do
      let(:other) do
        {
          id: "9999",
          billing_address: {city: "Queenstown"},
          mailing_address: {city: "Townsville"}
        }
      end

      it "updates the value on the existing complex type" do
        expect(result.billing_address.city).to(eq("Queenstown"))
      end

      it "assigns on the new complex type" do
        expect(result.mailing_address).to(eq(city: "Townsville"))
      end

      it "updates the scalar value" do
        expect(result.id).to(eq("9999"))
      end
    end

    context "when updating a nested attribute" do
      let(:other) { {billing_address: {city: "Greenville"}} }

      it "updates the nested attribute" do
        expect(result.name).to(eq(sample_object.name))
        expect(result.billing_address).to(eq(Foo::Address.new(
          city: "Greenville",
          country_code: "GB"
        )))
      end
    end

    context "when nilifying a scalar value" do
      let(:other) { {name: nil} }

      it "nils-out the value" do
        expect(result.id).to(be_nil)
      end
    end

    context "when nilifying a complex type" do
      let(:other) { {billing_address: nil} }

      it "nils-out the whole relation" do
        expect(result.billing_address).to(be_empty)
        expect(result.billing_address).to(be_a(Foo::Address))
      end
    end
  end

  describe "#to_h" do
    subject(:result) { sample_object.to_h }

    it "dumps the data to a hash" do
      expect(result).to(eq({
        name: "Acme",
        billing_address: {
          city: "Corpville",
          country_code: "GB"
        },
        lines: [
          {id: "1", name: "Line 1", quantity: 10, price: Money.new(12345, "EUR")}
        ]
      }))
    end
  end

  describe "#as_json" do
    subject(:result) { sample_object.as_json }

    it "serializes external types" do
      result => {lines:}
      expect(lines[0][:price]).to(eq(currency: "EUR", fractional: 12345))
    end
  end
end
