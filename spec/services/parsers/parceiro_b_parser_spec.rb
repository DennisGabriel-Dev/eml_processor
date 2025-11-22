require_relative "parser_helper"

RSpec.describe Parsers::ParceiroBParser do
  describe "#extract_name" do
    context "when name is in 'Nome completo:' format" do
      it "extracts the name correctly" do
        email_content = "Nome completo: Ricardo Almeida\nE-mail de contato: ricardo@example.com"
        parser = described_class.new(
          email_content,
          from_email: "contato@parceiroB.com",
          to_email: "vendas@suaempresa.com",
          subject: "Test"
        )

        expect(parser.send(:extract_name)).to eq("Ricardo Almeida")
      end
    end

    context "when name is in 'Cliente:' format" do
      it "extracts the name correctly" do
        email_content = "Cliente: Ana Costa\nEmail: ana@example.com"
        parser = described_class.new(
          email_content,
          from_email: "contato@parceiroB.com",
          to_email: "vendas@suaempresa.com",
          subject: "Test"
        )

        expect(parser.send(:extract_name)).to eq("Ana Costa")
      end
    end

    context "when name is in 'Nome do cliente:' format" do
      it "extracts the name correctly" do
        email_content = "Nome do cliente: Fernanda Lima\nTelefone: 61 93333-4444"
        parser = described_class.new(
          email_content,
          from_email: "contato@parceiroB.com",
          to_email: "vendas@suaempresa.com",
          subject: "Test"
        )

        expect(parser.send(:extract_name)).to eq("Fernanda Lima")
      end
    end

    context "when name is not present" do
      it "returns nil" do
        email_content = "E-mail: joao@example.com"
        parser = described_class.new(
          email_content,
          from_email: "contato@parceiroB.com",
          to_email: "vendas@suaempresa.com",
          subject: "Test"
        )

        expect(parser.send(:extract_name)).to be_nil
      end
    end
  end

  describe "#extract_email" do
    context "when email is in 'E-mail de contato:' format" do
      it "extracts the email correctly" do
        email_content = "Nome completo: Ricardo\nE-mail de contato: ricardo.almeida@example.com"
        parser = described_class.new(
          email_content,
          from_email: "contato@parceiroB.com",
          to_email: "vendas@suaempresa.com",
          subject: "Test"
        )

        expect(parser.send(:extract_email)).to eq("ricardo.almeida@example.com")
      end
    end

    context "when email is in 'Email:' format" do
      it "extracts the email correctly" do
        email_content = "Cliente: Ana\nEmail: ana.costa@example.com"
        parser = described_class.new(
          email_content,
          from_email: "contato@parceiroB.com",
          to_email: "vendas@suaempresa.com",
          subject: "Test"
        )

        expect(parser.send(:extract_email)).to eq("ana.costa@example.com")
      end
    end

    context "when email is in 'E-mail:' format" do
      it "extracts the email correctly" do
        email_content = "Nome: João\nE-mail: joao@example.com"
        parser = described_class.new(
          email_content,
          from_email: "contato@parceiroB.com",
          to_email: "vendas@suaempresa.com",
          subject: "Test"
        )

        expect(parser.send(:extract_email)).to eq("joao@example.com")
      end
    end

    context "when email is not present" do
      it "returns nil" do
        email_content = "Nome: João\nTelefone: (11) 91234-5678"
        parser = described_class.new(
          email_content,
          from_email: "contato@parceiroB.com",
          to_email: "vendas@suaempresa.com",
          subject: "Test"
        )

        expect(parser.send(:extract_email)).to be_nil
      end
    end
  end

  describe "#extract_phone" do
    context "when phone has area code without parentheses" do
      it "extracts the phone correctly" do
        email_content = "Nome: Ricardo\nE-mail: ricardo@example.com\nTelefone: 41 98888-2222"
        parser = described_class.new(
          email_content,
          from_email: "contato@parceiroB.com",
          to_email: "vendas@suaempresa.com",
          subject: "Test"
        )

        expect(parser.send(:extract_phone)).to eq("41 98888-2222")
      end
    end

    context "when phone has country code" do
      it "extracts the phone correctly" do
        email_content = "Nome: Ana\nE-mail: ana@example.com\nTelefone: +55 31 97777-1111"
        parser = described_class.new(
          email_content,
          from_email: "contato@parceiroB.com",
          to_email: "vendas@suaempresa.com",
          subject: "Test"
        )

        expect(parser.send(:extract_phone)).to eq("+55 31 97777-1111")
      end
    end

    context "when phone is not present" do
      it "returns nil" do
        email_content = "Nome: João\nE-mail: joao@example.com"
        parser = described_class.new(
          email_content,
          from_email: "contato@parceiroB.com",
          to_email: "vendas@suaempresa.com",
          subject: "Test"
        )

        expect(parser.send(:extract_phone)).to be_nil
      end
    end
  end

  describe "#extract_product_code" do
    context "when product code is in 'Código do produto:' format" do
      it "extracts the product code correctly" do
        email_content = "Código do produto: PROD-888"
        parser = described_class.new(
          email_content,
          from_email: "contato@parceiroB.com",
          to_email: "vendas@suaempresa.com",
          subject: "Test"
        )

        expect(parser.send(:extract_product_code)).to eq("PROD-888")
      end
    end

    context "when product code is in 'Produto de interesse:' format" do
      it "extracts the product code correctly" do
        email_content = "Produto de interesse: PROD-555"
        parser = described_class.new(
          email_content,
          from_email: "contato@parceiroB.com",
          to_email: "vendas@suaempresa.com",
          subject: "Test"
        )

        expect(parser.send(:extract_product_code)).to eq("PROD-555")
      end
    end

    context "when product code is in 'Produto:' format" do
      it "extracts the product code correctly" do
        email_content = "Produto: PROD-999"
        parser = described_class.new(
          email_content,
          from_email: "contato@parceiroB.com",
          to_email: "vendas@suaempresa.com",
          subject: "Test"
        )

        expect(parser.send(:extract_product_code)).to eq("PROD-999")
      end
    end

    context "when product code is in the subject" do
      it "extracts the product code from subject with PROD- prefix" do
        email_content = "Informações do cliente."
        parser = described_class.new(
          email_content,
          from_email: "contato@parceiroB.com",
          to_email: "vendas@suaempresa.com",
          subject: "Solicitação recebida - PROD-888"
        )

        expect(parser.send(:extract_product_code)).to eq("PROD-888")
      end
    end

    context "when product code is not present" do
      it "returns nil" do
        email_content = "Informações do cliente."
        parser = described_class.new(
          email_content,
          from_email: "contato@parceiroB.com",
          to_email: "vendas@suaempresa.com",
          subject: "Test"
        )

        expect(parser.send(:extract_product_code)).to be_nil
      end
    end
  end

  describe "#call" do
    it "returns a hash with all extracted data" do
      email_content = <<~EMAIL
        Prezados,

        Informações do cliente:

        Nome completo: Ricardo Almeida
        E-mail de contato: ricardo.almeida@example.com
        Telefone: 41 98888-2222
        Código do produto: PROD-888

        Grato,
        Equipe Parceiro B
      EMAIL

      parser = described_class.new(
        email_content,
        from_email: "contato@parceiroB.com",
        to_email: "vendas@suaempresa.com",
        subject: "Solicitação recebida - PROD-888"
      )

      result = parser.call

      expect(result).to eq({
        name: "Ricardo Almeida",
        email: "ricardo.almeida@example.com",
        phone: "41 98888-2222",
        product_code: "PROD-888",
        subject: "Solicitação recebida - PROD-888"
      })
    end

    context "with real email file (email5.eml)" do
      it "extracts all data correctly" do
        email_content = read_email_file("email5.eml")
        parsed = parse_email_file(email_content)

        parser = described_class.new(
          parsed[:body],
          from_email: parsed[:from_email],
          to_email: parsed[:to_email],
          subject: parsed[:subject]
        )

        result = parser.call

        expect(result[:name]).to eq("Ricardo Almeida")
        expect(result[:email]).to eq("ricardo.almeida@example.com")
        expect(result[:phone]).to eq("41 98888-2222")
        expect(result[:product_code]).to eq("PROD-888")
        expect(result[:subject]).to eq("Solicitação recebida - PROD-888")
      end
    end

    context "with real email file (email6.eml)" do
      it "extracts all data correctly" do
        email_content = read_email_file("email6.eml")
        parsed = parse_email_file(email_content)

        parser = described_class.new(
          parsed[:body],
          from_email: parsed[:from_email],
          to_email: parsed[:to_email],
          subject: parsed[:subject]
        )

        result = parser.call

        expect(result[:name]).to eq("Fernanda Lima")
        expect(result[:email]).to be_nil
        expect(result[:phone]).to eq("61 93333-4444")
        expect(result[:product_code]).to eq("PROD-999")
        expect(result[:subject]).to eq("Pedido de informações - PROD-999")
      end
    end

    context "with real email file (email4.eml)" do
      it "extracts all data correctly" do
        email_content = read_email_file("email4.eml")
        parsed = parse_email_file(email_content)

        parser = described_class.new(
          parsed[:body],
          from_email: parsed[:from_email],
          to_email: parsed[:to_email],
          subject: parsed[:subject]
        )

        result = parser.call

        expect(result[:name]).to eq("Ana Costa")
        expect(result[:email]).to eq("ana.costa@example.com")
        expect(result[:phone]).to eq("+55 31 97777-1111")
        expect(result[:product_code]).to eq("PROD-555")
        expect(result[:subject]).to eq("Cliente interessado no PROD-555")
      end
    end
  end
end
