require "rails_helper"

RSpec.describe EmailFile, type: :model do
  describe "enums" do
    it "has status enum with correct values" do
      expect(EmailFile.statuses.keys).to match_array(%w[pending processing completed failed])
    end
  end

  describe "validations" do
    it "requires status to be present" do
      email_file = EmailFile.new(from_email: "test@example.com", to_email: "dest@example.com", original_subject: "Test")
      expect(email_file).not_to be_valid
      expect(email_file.errors[:status]).to include("can't be blank")
    end

    it "requires from_email to be present" do
      email_file = EmailFile.new(status: :pending, to_email: "dest@example.com", original_subject: "Test")
      expect(email_file).not_to be_valid
      expect(email_file.errors[:from_email]).to include("can't be blank")
    end

    it "requires to_email to be present" do
      email_file = EmailFile.new(status: :pending, from_email: "test@example.com", original_subject: "Test")
      expect(email_file).not_to be_valid
      expect(email_file.errors[:to_email]).to include("can't be blank")
    end

    it "requires original_subject to be present" do
      email_file = EmailFile.new(status: :pending, from_email: "test@example.com", to_email: "dest@example.com")
      expect(email_file).not_to be_valid
      expect(email_file.errors[:original_subject]).to include("can't be blank")
    end
  end

  describe "status enum" do
    it "can be set to pending" do
      email_file = EmailFile.new(status: :pending)
      expect(email_file.status).to eq("pending")
    end

    it "can be set to processing" do
      email_file = EmailFile.new(status: :processing)
      expect(email_file.status).to eq("processing")
    end

    it "can be set to completed" do
      email_file = EmailFile.new(status: :completed)
      expect(email_file.status).to eq("completed")
    end

    it "can be set to failed" do
      email_file = EmailFile.new(status: :failed)
      expect(email_file.status).to eq("failed")
    end
  end
end
