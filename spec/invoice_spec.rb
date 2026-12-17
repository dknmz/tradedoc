RSpec.describe(Tradedoc::Model::Invoice) do
  subject(:parsed) { Tradedoc.parse(sample_xml) }

  let(:comprehensive_model) do
    Tradedoc::Model::Invoice.new(
      specification_id: "urn:cen.eu:en16931:2017#compliant#urn:fdc:peppol.eu:2017:poacc:billing:3.0",
      business_process_id: "urn:fdc:peppol.eu:2017:poacc:billing:01:1.0",
      invoice_number: "INV-260824-40000",
      issue_date: Date.new(2026, 8, 24),
      invoice_type_code: "380",
      currency_code: "EUR",
      due_date: Date.new(2026, 9, 30),
      purchase_order_number: "PO-12345",
      note: "Please pay promptly",
      invoice_period: {
        start_date: Date.new(2026, 7, 1),
        end_date: Date.new(2026, 7, 31)
      },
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
      supplier: {
        name: "Acme GmbH",
        vat_number: "DE00002",
        legal_registration_id: "X/00002",
        address: {
          country: {iso_code: "DE"},
          city: "Hamburg",
          postal_code: "20251",
          lines: ["Eppendorfer Landstraße 24"]
        },
        electronic_address: {
          id: "1111111133",
          scheme: "9945"
        }
      },
      payment_means: [
        {
          receiving_account: {
            scheme_name: "IBAN",
            account_number: "010000001"
          }
        },
        {
          receiving_account: {
            scheme_name: "SWIFT",
            account_number: "02000002",
            financial_institution: {
              id: "DKDKABCD"
            }
          }
        }
      ],
      lines: [
        {
          id: "1",
          product: {
            name: "ACME Anvil",
            description: "500kg anvil",
            seller_assigned_id: "ANV500",
            tax_category: {code: "S", tax_scheme: "VAT", rate_percent: 23.0}
          },
          invoiced_quantity: {amount: 1.0, unit_code: "C62"},
          price: {
            gross: Money.new(2438_21, "EUR"),
            net: Money.new(2438_21, "EUR"),
            base_quantity: {amount: 1.0, unit_code: "C62"}
          },
          total_excluding_tax: Money.new(2438_21, "EUR")
        }
      ],
      monetary_total: {
        line_items_tax_exclusive: Money.new(2438_21, "EUR"),
        tax_exclusive: Money.new(2438_21, "EUR"),
        tax_inclusive: Money.new(2999_00, "EUR"),
        payable: Money.new(2999_00, "EUR"),
        tax_breakdown: {
          total_tax: Money.new(560_79, "EUR"),
          subtotals: [
            {
              taxable_amount: Money.new(2438_21, "EUR"),
              tax_amount: Money.new(560_79, "EUR"),
              tax_category: {code: "S", tax_scheme: "VAT", rate_percent: 23.0}
            }
          ]
        }
      }
    )
  end

  shared_examples_for "format identification" do |expected_format|
    # We'll assume the parent `describe` block is the name/label of the format
    expected_format ||= metadata.dig(:parent_example_group, :description)

    it "identifies the document as #{expected_format}" do
      expect(Tradedoc.detect(sample_xml)[0].label).to(eq(expected_format))
    end
  end

  shared_examples_for "parsing essential attributes" do
    it "includes invoice essentials" do
      expect(parsed).to(have_attributes(
        issue_date: be_a(Date),
        invoice_number: be_a(String),
        invoice_type_code: "380",
        currency_code: be_a(String),
        due_date: be_a(Date)
      ))
    end

    it "includes payment means" do
      expect(parsed.payment_means.count).to(be_positive)
      expect(parsed.payment_means).to(all(have_attributes(
        type_code: be_a(Tradedoc::Code::PaymentMeansType),
        receiving_account: be_a(Tradedoc::Model::FinancialAccount)
      )))
    end

    it "include supplier details" do
      expect(parsed.supplier).to(have_attributes(
        name: be_a(String)
      ))
      expect(parsed.buyer.address).to(have_attributes(
        country: be_a(Tradedoc::Model::Country)
      ))
    end

    it "include buyer details" do
      expect(parsed.buyer).to(have_attributes(
        name: be_a(String)
      ))
      expect(parsed.buyer.address).to(have_attributes(
        country: be_a(Tradedoc::Model::Country)
      ))
    end

    it "includes monetary totals" do
      expect(parsed.monetary_total).to(have_attributes(
        line_items_tax_exclusive: be_a(Money),
        tax_exclusive: be_a(Money),
        tax_inclusive: be_a(Money),
        payable: be_a(Money)
      ))

      expect(parsed.monetary_total.tax_breakdown).to(have_attributes(
        total_tax: be_a(Money)
      ))
    end

    it "include line items" do
      line_items = parsed.line_items

      expect(line_items.count).to(be_positive)

      expect(line_items).to(all(have_attributes(
        id: be_a(String),
        total_excluding_tax: be_a(Money)
      )))

      expect(line_items.map(&:product)).to(all(have_attributes(
        name: be_a(String)
      )))

      expect(line_items.map(&:price)).to(all(have_attributes(
        net: be_a(Money)
      )))
    end

    it "includes seller VAT number" do
      expect(parsed.supplier.vat_number).to(be_a(String))
    end

    it "includes seller company ID" do
      expect(parsed.supplier.legal_registration_id).to(be_a(String))
    end
  end

  shared_examples_for "serializing essential attributes" do
    # We'll assume the parent `describe` block is the name/label of the format
    format_name ||= metadata.dig(:parent_example_group, :description)
    fmt = Tradedoc.format_from(format_name)

    it "can serialize an empty model" do
      empty_model = Tradedoc::Model::Invoice.new

      expect(empty_model.dump(fmt)).to(be_a(Nokogiri::XML::Document))
    end

    it "can serialize a comprehensive model" do
      expect(comprehensive_model.dump(fmt)).to(be_a(Nokogiri::XML::Document))
    end

    it "preserves attributes when re-parsing" do
      dumped = comprehensive_model.dump(fmt)
      parsed = Tradedoc.parse(dumped)
      expect(parsed.dump(fmt).to_xml).to(eq(dumped.to_xml))
    end
  end

  describe "APEH" do
    let(:sample_xml) { File.read("spec/format/apeh/samples/invoice.xml") }

    it_behaves_like "format identification"
  end

  describe "CII" do
    let(:sample_xml) { File.read("spec/format/cii/samples/CII_example1.xml") }

    it_behaves_like "format identification"
    it_behaves_like "parsing essential attributes"
    it_behaves_like "serializing essential attributes"

    it "can parse a sample file and dump it back to valid CII" do
      parsed = Tradedoc.parse(sample_xml)
      expect(parsed).to(be_a(described_class))

      validate_schema(parsed.dump(:cii), "spec/format/cii/xsd/data/standard/CrossIndustryInvoice_100pD16B.xsd")
    end

    context "when the XML contains extraneous whitespace" do
      let(:sample_xml) { <<~XML }
        <?xml version="1.0" encoding="UTF-8"?>
        <rsm:CrossIndustryInvoice
          xmlns:qdt="urn:un:unece:uncefact:data:standard:QualifiedDataType:100"
          xmlns:ram="urn:un:unece:uncefact:data:standard:ReusableAggregateBusinessInformationEntity:100"
          xmlns:rsm="urn:un:unece:uncefact:data:standard:CrossIndustryInvoice:100"
          xmlns:udt="urn:un:unece:uncefact:data:standard:UnqualifiedDataType:100"
          xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance">
          <rsm:ExchangedDocument>
            <ram:ID>  INV-2026-08-1928  </ram:ID>
            <ram:TypeCode>
              380
            </ram:TypeCode>
            <ram:IssueDateTime>
              <udt:DateTimeString format="102">
                20260126
              </udt:DateTimeString>
            </ram:IssueDateTime>
          </rsm:ExchangeDocument>
        </rsm:CrossIndustryInvoice>
      XML

      it "can parse the document" do
        parsed = Tradedoc.parse(sample_xml)
        expect(parsed.issue_date).to(eq(Date.new(2026, 1, 26)))
        expect(parsed.invoice_type_code).to(eq("380"))
        expect(parsed.invoice_number).to(eq("INV-2026-08-1928"))
      end
    end

    describe "validating with Schematron", skip: "not yet valid" do
      let(:generated_xmldoc) { comprehensive_model.dump(:cii) }

      it "generates a valid EN16931 document", schematron: "cii/EN16931-CII.xsl" do
        expect(generated_xmldoc).to(be_valid)
      end

      it "generates a valid Peppol document", schematron: "cii/PEPPOL-EN16931-CII.xsl" do
        expect(generated_xmldoc).to(be_valid)
      end
    end
  end

  describe "FacturaE" do
    Dir.glob("spec/format/facturae/samples/facturae-*.{xml,xsig}").each do |path|
      context "with #{File.basename(path)}" do
        let(:sample_xml) { File.read(path) }
        it_behaves_like "format identification", "FacturaE"
      end
    end
  end

  describe "FatturaPA" do
    let(:sample_xml) { File.read("spec/format/fatturapa/samples/IT01234567890_FPR02.xml") }

    it_behaves_like "format identification"
  end

  describe "ISDOC" do
    let(:sample_xml) { File.read("spec/format/isdoc/samples/invoice.isdoc") }

    it_behaves_like "format identification"
  end

  describe "KSeF" do
    let(:sample_xml) { File.read("spec/format/ksef/samples/invoice-template-fa-3-with-custom-Subject2.xml") }

    it_behaves_like "format identification"
  end

  describe "myDATA" do
    let(:sample_xml) { File.read("spec/format/mydata/samples/SampleXML_1.1_taxes_per_line_MYDATA_GR.xml") }

    it_behaves_like "format identification"
  end

  describe "NAV" do
    let(:sample_xml) { File.read("spec/format/nav/samples/invoice.xml") }

    it_behaves_like "format identification"
  end

  describe "UBL" do
    let(:sample_xml) { File.read("spec/format/ubl/samples/UBL-Invoice-2.1-Example.xml") }

    it_behaves_like "format identification"
    it_behaves_like "parsing essential attributes"
    it_behaves_like "serializing essential attributes"

    it "can parse a sample file and dump it back to valid UBL" do
      parsed = Tradedoc.parse(sample_xml)
      expect(parsed).to(be_a(described_class))

      validate_schema(parsed.dump(:ubl), "spec/format/ubl/xsd/maindoc/UBL-Invoice-2.4.xsd")
    end

    describe "validation with Schematron" do
      let(:generated_xmldoc) { comprehensive_model.dump(:ubl) }

      it "generates a valid EN16931 document", schematron: "ubl/EN16931-UBL" do
        expect(generated_xmldoc).to(be_valid)
      end

      it "generates a valid Peppol document", schematron: "ubl/PEPPOL-EN16931-UBL" do
        expect(generated_xmldoc).to(be_valid)
      end
    end
  end

  describe "ZUGFeRDv1" do
    let(:sample_xml) { File.read("spec/format/zugferdv1/samples/ZUGFeRD-invoice.xml") }

    it_behaves_like "format identification"
  end
end
