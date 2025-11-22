module Parsers
  class BaseParser
    attr_reader :email_content, :from_email, :to_email, :subject

    def initialize(email_content, from_email:, to_email:, subject:)
      @email_content = email_content
      @from_email = from_email
      @to_email = to_email
      @subject = subject
    end

    def call
      {
        name: extract_name,
        email: extract_email,
        phone: extract_phone,
        product_code: extract_product_code,
        subject: @subject
      }
    end

    private

    def extract_name
      raise NotImplementedError, "#{self.class} deve implementar o método extract_name"
    end

    def extract_email
      raise NotImplementedError, "#{self.class} deve implementar o método extract_email"
    end

    def extract_phone
      raise NotImplementedError, "#{self.class} deve implementar o método extract_phone"
    end

    def extract_product_code
      raise NotImplementedError, "#{self.class} deve implementar o método extract_product_code"
    end
  end
end
