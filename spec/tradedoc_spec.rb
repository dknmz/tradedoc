# frozen_string_literal: true

RSpec.describe Tradedoc do
  it "has a version number" do
    expect(Tradedoc::VERSION).not_to be nil
  end

  describe ".detect" do
    subject(:result) { Tradedoc.detect(source) }

    context "with UBL Remittance Advice" do
      let(:source) { File.read("spec/format/ubl/samples/UBL-RemittanceAdvice-2.0-Example.xml") }

      it "detects the format and type" do
        expect(result).to(eq([Tradedoc::Format::UBL, Tradedoc::Format::UBL::Coder::RemittanceAdvice]))
      end
    end

    context "with a minimal, irrelevant XML document" do
      let(:source) { "<root/>" }

      it "doesn't detect anything" do
        expect(result).to(be_nil)
      end
    end
  end

  describe ".file_extensions" do
    subject(:result) { Tradedoc.file_extensions }

    it "returns the expected set" do
      expect(result).to(eq(Set[".isdoc", ".xml", ".xsig"]))
    end
  end

  describe ".parse" do
    subject(:result) { Tradedoc.parse(source) }

    context "with UBL Remittance Advice" do
      let(:source) { File.read("spec/format/ubl/samples/UBL-RemittanceAdvice-2.0-Example.xml") }

      it "parses directly to a model" do
        expect(result).to(be_a(Tradedoc::Model::RemittanceAdvice))
      end
    end

    context "with an empty string" do
      let(:source) { "" }

      it "raises an error" do
        expect { result }.to(raise_error(Tradedoc::EmptyDocumentError))
      end
    end

    context "with an empty document" do
      let(:source) { "</>" }

      it "raises an error" do
        expect { result }.to(raise_error(Tradedoc::EmptyDocumentError))
      end
    end

    context "with nil" do
      let(:source) { nil }

      it "raises an error" do
        expect { result }.to(raise_error(Tradedoc::EmptyDocumentError))
      end
    end

    context "with an unknown document" do
      let(:source) { "<root/>" }

      it "raises an error" do
        expect { result }.to(raise_error(Tradedoc::UnknownDocumentError))
      end
    end
  end
end
