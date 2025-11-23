module Parsers
  class CustomParser < BaseParser
    private

    def extract_name
      # Formato: "Name of customer: Yosh Nakamura" or "Name: Yosh Nakamura"
      match = email_content.match(/Name(?: customer)?:\s*(.+?)(?:\n|$)/i)
      match ? match[1].strip : nil
    end

    def extract_email
      # Formato: "Email: yosh.nakamura@email.com"
      match = email_content.match(/Email:\s*(.+?)(?:\n|$)/i)
      match ? match[1].strip : nil
    end

    def extract_phone
      # Formato: "Phone: (877) 873-123-123"
      match = email_content.match(/Phone:\s*(.+?)(?:\n|$)/i)
      match ? match[1].strip : nil
    end

    def extract_product_code
      # Formato: "product code ABC123" or "Product ABC123" or do subject "Product ABC123"
      match = email_content.match(/product(?: code)?[:\s]+([A-Z0-9-]+)/i)
      return match[1].strip if match

      # If not found in the body, try to extract from the subject
      subject_match = subject.match(/product(?: code)?[:\s]+([A-Z0-9-]+)/i)
      subject_match ? subject_match[1].strip : nil
    end
  end
end
