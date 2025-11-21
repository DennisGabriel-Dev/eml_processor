require "rails_helper"

RSpec.describe ProcessingLog, type: :model do
  describe "associations" do
    it "belongs to email_file" do
      association = ProcessingLog.reflect_on_association(:email_file)
      expect(association).not_to be_nil
      expect(association.macro).to eq(:belongs_to)
      expect(association.options[:optional]).to be_nil
    end

    it "belongs to customer optionally" do
      association = ProcessingLog.reflect_on_association(:customer)
      expect(association).not_to be_nil
      expect(association.macro).to eq(:belongs_to)
      expect(association.options[:optional]).to be true
    end
  end

  describe "validations" do
    it "requires parser_used to be present" do
      email_file = EmailFile.create!(status: :pending, from_email: "test@example.com", to_email: "dest@example.com", original_subject: "Test")
      log = ProcessingLog.new(email_file: email_file, success: true)
      expect(log).not_to be_valid
      expect(log.errors[:parser_used]).to include("can't be blank")
    end

    it "requires success to be true or false" do
      email_file = EmailFile.create!(status: :pending, from_email: "test@example.com", to_email: "dest@example.com", original_subject: "Test")
      log = ProcessingLog.new(email_file: email_file, parser_used: "TestParser", success: nil)
      expect(log).not_to be_valid
      expect(log.errors[:success]).to include("is not included in the list")
    end

    it "accepts success as true" do
      email_file = EmailFile.create!(status: :pending, from_email: "test@example.com", to_email: "dest@example.com", original_subject: "Test")
      log = ProcessingLog.new(email_file: email_file, parser_used: "TestParser", success: true)
      expect(log).to be_valid
    end

    it "accepts success as false" do
      email_file = EmailFile.create!(status: :pending, from_email: "test@example.com", to_email: "dest@example.com", original_subject: "Test")
      log = ProcessingLog.new(email_file: email_file, parser_used: "TestParser", success: false)
      expect(log).to be_valid
    end
  end

  describe "when creating a processing log" do
    let(:email_file) { EmailFile.create!(status: :pending, from_email: "test@example.com", to_email: "dest@example.com", original_subject: "Test") }

    context "with valid attributes" do
      it "is valid" do
        log = ProcessingLog.new(
          email_file: email_file,
          parser_used: "FornecedorAParser",
          success: true,
          extracted_data: { name: "João", email: "joao@example.com" }
        )
        expect(log).to be_valid
      end
    end

    context "without parser_used" do
      it "is invalid" do
        log = ProcessingLog.new(email_file: email_file, success: true)
        expect(log).not_to be_valid
        expect(log.errors[:parser_used]).to include("can't be blank")
      end
    end

    context "with customer association" do
      let(:customer) { Customer.create!(name: "João", product_code: "ABC123", email: "joao@example.com") }

      it "can be associated with a customer" do
        log = ProcessingLog.create!(
          email_file: email_file,
          parser_used: "FornecedorAParser",
          success: true,
          customer: customer,
          extracted_data: { name: "João", email: "joao@example.com" }
        )
        expect(log.customer).to eq(customer)
      end
    end
  end
end
