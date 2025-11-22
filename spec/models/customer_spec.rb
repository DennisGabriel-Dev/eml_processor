require "rails_helper"

RSpec.describe Customer, type: :model do
  describe "validations" do
    it "requires name to be present" do
      customer = Customer.new(product_code: "ABC123", email: "test@example.com")
      expect(customer).not_to be_valid
      expect(customer.errors[:name]).to include("can't be blank")
    end

    it "requires product_code to be present" do
      customer = Customer.new(name: "João", email: "test@example.com")
      expect(customer).not_to be_valid
      expect(customer.errors[:product_code]).to include("can't be blank")
    end

    context "when email and phone are both blank" do
      it "is invalid" do
        customer = Customer.new(name: "João", product_code: "ABC123")
        expect(customer).not_to be_valid
        expect(customer.errors[:base]).to include("Deve ter pelo menos email ou telefone")
      end
    end

    context "when email is present" do
      it "is valid" do
        customer = Customer.new(name: "João", product_code: "ABC123", email: "joao@example.com")
        expect(customer).to be_valid
      end
    end

    context "when phone is present" do
      it "is valid" do
        customer = Customer.new(name: "João", product_code: "ABC123", phone: "(11) 91234-5678")
        expect(customer).to be_valid
      end
    end

    context "when both email and phone are present" do
      it "is valid" do
        customer = Customer.new(
          name: "João",
          product_code: "ABC123",
          email: "joao@example.com",
          phone: "(11) 91234-5678"
        )
        expect(customer).to be_valid
      end
    end
  end
end
