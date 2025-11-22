module Parsers
  class FornecedorAParser < BaseParser
    private

    def extract_name
      # Formato: "Nome do cliente: João da Silva" ou "Nome: João da Silva"
      match = email_content.match(/Nome(?: do cliente)?:\s*(.+?)(?:\n|$)/i)
      match ? match[1].strip : nil
    end

    def extract_email
      # Formato: "E-mail: joao.silva@example.com"
      match = email_content.match(/E-mail:\s*(.+?)(?:\n|$)/i)
      match ? match[1].strip : nil
    end

    def extract_phone
      # Formato: "Telefone: (11) 91234-5678" ou "Telefone: 21 99876-5432"
      match = email_content.match(/Telefone:\s*(.+?)(?:\n|$)/i)
      match ? match[1].strip : nil
    end

    def extract_product_code
      # Formato: "produto de código ABC123" ou "Produto ABC123" ou do subject "Produto ABC123"
      match = email_content.match(/produto(?: de código)?[:\s]+([A-Z0-9-]+)/i)
      return match[1].strip if match

      # Se não encontrar no corpo, tenta extrair do subject
      subject_match = subject.match(/Produto[:\s]+([A-Z0-9-]+)/i)
      subject_match ? subject_match[1].strip : nil
    end
  end
end
