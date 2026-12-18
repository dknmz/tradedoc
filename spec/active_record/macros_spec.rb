RSpec.describe("Macros") do
  before do
    klass = Class.new(ActiveRecord::Base) do
      self.table_name = :documents

      has_tradedoc :data
    end

    stub_const("Foo::Model", klass)
  end

  let(:type_instance) { Foo::Model.type_for_attribute(:data) }

  context "when using default configuration" do
    before { Foo::Model.has_tradedoc(:data) }

    it "is configured to use the DocumentType" do
      expect(type_instance).to(be_a(Tradedoc::ActiveRecord::DocumentType))
      expect(type_instance.storage_format).to(eq(Tradedoc::Format::UBL))
    end
  end

  context "when defining a model class as a Symbol" do
    before { Foo::Model.has_tradedoc(:data, model_class: :remittance_advice) }

    it "configures with the right model" do
      expect(type_instance).to(be_a(Tradedoc::ActiveRecord::DocumentType))
      expect(type_instance.model_class).to(eq(Tradedoc::Model::RemittanceAdvice))
    end
  end

  context "when defining a model class as a String" do
    before { Foo::Model.has_tradedoc(:data, model_class: "invoice") }

    it "configures with the right model" do
      expect(type_instance).to(be_a(Tradedoc::ActiveRecord::DocumentType))
      expect(type_instance.model_class).to(eq(Tradedoc::Model::Invoice))
    end
  end

  context "when defining the storage format" do
    before { Foo::Model.has_tradedoc(:data, storage_format: :cii) }

    it "is configured to use the wanted format" do
      expect(type_instance).to(be_a(Tradedoc::ActiveRecord::DocumentType))
      expect(type_instance.storage_format).to(eq(Tradedoc::Format::CII))
    end
  end
end
