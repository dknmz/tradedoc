require_relative "spec_helper"

RSpec.describe(Tradedoc::ActiveRecord::DocumentType) do
  let(:instance) { described_class.new(**opts) }
  let(:opts) { {} }

  let(:ubl_invoice_xml) { File.read("spec/format/ubl/samples/UBL-Invoice-2.1-Example.xml") }
  let(:ubl_remittance_advice_xml) { File.read("spec/format/ubl/samples/UBL-RemittanceAdvice-2.0-Example.xml") }

  describe "#deserialize" do
    subject(:result) { instance.deserialize(value) }

    context "with a valid document as a String" do
      let(:value) { ubl_invoice_xml }

      it { is_expected.to(be_a(Tradedoc::Model::Invoice)) }
    end

    context "with nil" do
      let(:value) { nil }

      it { is_expected.to(be_nil) }
    end

    context "when model_class is configured" do
      let(:model_class) { Tradedoc::Model::Invoice }
      let(:opts) { {model_class:} }

      context "when an invoice is given" do
        let(:value) { ubl_invoice_xml }

        it "doesn't emit a warning" do
          expect { result }.not_to(output(/but expected/).to_stderr)
        end
      end

      context "when the wrong type is given" do
        let(:value) { ubl_remittance_advice_xml }

        it { is_expected.to(be_a(Tradedoc::Model::RemittanceAdvice)) }

        it "emits a warning of the mismatch" do
          expect { result }.to(output(/but expected #{model_class}/).to_stderr)
        end
      end
    end
  end

  describe "#serialize" do
    subject(:result) { instance.serialize(value) }

    context "with a valid model" do
      let(:value) { Tradedoc.parse(ubl_invoice_xml) }

      context "with the default configuration" do
        it "serializes to UBL XML" do
          expect(result).to(be_a(String))
          expect(result).to(include("urn:oasis:names:specification:ubl:"))
        end
      end

      context "when configured to serialize to CII" do
        let(:opts) { {storage_format: :cii} }

        it "serializes to CII XML" do
          expect(result).to(be_a(String))
          expect(result).to(include("urn:un:unece:uncefact:"))
        end
      end
    end
  end

  describe "#cast" do
    subject(:result) { instance.cast(value) }

    context "with nil" do
      let(:value) { nil }

      it { is_expected.to(be_nil) }
    end

    context "with a model instance" do
      let(:model) { Tradedoc::Model::Invoice.new(invoice_number: "1234") }
      let(:value) { model }

      it { is_expected.to(eq(model)) }
    end

    context "with an XML string" do
      let(:value) { ubl_invoice_xml }

      it { is_expected.to(be_a(Tradedoc::Model::Invoice)) }
    end

    context "with a Hash" do
      let(:value) { {invoice_number: "1234"} }

      context "when `model_class` is not set" do
        it "raises an error" do
          expect { result }.to(raise_error(ArgumentError, "can't cast from Hash: the `model_class` option is not set"))
        end
      end

      context "when `model_class` is set" do
        let(:opts) { {model_class: Tradedoc::Model::Invoice} }

        it { is_expected.to(be_a(Tradedoc::Model::Invoice)) }
      end
    end

    context "with an unsupported source type" do
      let(:value) { [] }

      it "raises an error" do
        expect { result }.to(raise_error(ArgumentError, "can't cast from 'Array'"))
      end
    end
  end

  describe "#changed_in_place?" do
    before do
      klass = Class.new(ActiveRecord::Base) do
        self.table_name = :documents

        has_tradedoc :data
      end

      stub_const("Foo::Model", klass)
    end

    it "recognizes deep updates" do
      record = Foo::Model.create!(data: Tradedoc::Model::Invoice.new(invoice_number: "1234"))
      # data must be deserialized before checking if it has changed
      record.data
      expect(record).not_to(be_changed)
      expect(record.attribute_changed?(:data)).to(be(false))
      record.data.buyer.name = "Acme"
      expect(record).to(be_changed)
      expect(record.attribute_changed?(:data)).to(be(true))
    end

    it "recognizes when no changes were made" do
      record = Foo::Model.create!(data: Tradedoc::Model::Invoice.new(invoice_number: "1234"))
      # data must be deserialized before checking if it has changed
      record.data
      expect(record).not_to(be_changed)
      expect(record.attribute_changed?(:data)).to(eq(false))
      expect(record.changed_attribute_names_to_save).to(be_empty)
    end
  end
end
