module Parsers
  class ParceiroBParser < BaseParser
    private

    def extract_name
      # Formato: "Nome completo: Ricardo Almeida" ou "Cliente: Ana Costa" ou "Nome do cliente: Fernanda Lima"
      match = email_content.match(/^(?:Nome completo|Cliente|Nome do cliente):\s*(.+?)(?:\n|$)/im)
      match ? match[1].strip : nil
    end

    def extract_email
      # Formato: "E-mail de contato: ricardo.almeida@example.com" ou "Email: ana.costa@example.com"
      match = email_content.match(/(?:E-mail de contato|Email|E-mail):\s*(.+?)(?:\n|$)/i)
      match ? match[1].strip : nil
    end

    def extract_phone
      # Formato: "Telefone: 41 98888-2222" ou "Telefone: +55 31 97777-1111"
      match = email_content.match(/Telefone:\s*(.+?)(?:\n|$)/i)
      match ? match[1].strip : nil
    end

    def extract_product_code
      # Formato: "Código do produto: PROD-888" ou "Produto de interesse: PROD-555" ou "Produto: PROD-999"
      match = email_content.match(/(?:Código do produto|Produto de interesse|Produto):\s*([A-Z0-9-]+)/i)
      return match[1].strip if match

      # Se não encontrar no corpo, tenta extrair do subject "PROD-XXX"
      subject_match = subject.match(/PROD-([A-Z0-9-]+)/i)
      subject_match ? "PROD-#{subject_match[1].strip}" : nil
    end
  end
end
