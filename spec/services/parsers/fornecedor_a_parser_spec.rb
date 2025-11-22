require_relative "parser_helper"

RSpec.describe Parsers::FornecedorAParser do
  describe "#extract_name" do
    context "when name is in 'Nome do cliente:' format" do
      it "extracts the name correctly" do
        email_content = "Nome do cliente: João da Silva\nE-mail: joao@example.com"
        parser = described_class.new(
          email_content,
          from_email: "loja@fornecedorA.com",
          to_email: "vendas@suaempresa.com",
          subject: "Test"
        )

        expect(parser.send(:extract_name)).to eq("João da Silva")
      end
    end

    context "when name is in 'Nome:' format" do
      it "extracts the name correctly" do
        email_content = "Nome: Maria Oliveira\nE-mail: maria@example.com"
        parser = described_class.new(
          email_content,
          from_email: "loja@fornecedorA.com",
          to_email: "vendas@suaempresa.com",
          subject: "Test"
        )

        expect(parser.send(:extract_name)).to eq("Maria Oliveira")
      end
    end

    context "when name is not present" do
      it "returns nil" do
        email_content = "E-mail: joao@example.com"
        parser = described_class.new(
          email_content,
          from_email: "loja@fornecedorA.com",
          to_email: "vendas@suaempresa.com",
          subject: "Test"
        )

        expect(parser.send(:extract_name)).to be_nil
      end
    end
  end

  describe "#extract_email" do
    it "extracts the email correctly" do
      email_content = "Nome: João\nE-mail: joao.silva@example.com\nTelefone: (11) 91234-5678"
      parser = described_class.new(
        email_content,
        from_email: "loja@fornecedorA.com",
        to_email: "vendas@suaempresa.com",
        subject: "Test"
      )

      expect(parser.send(:extract_email)).to eq("joao.silva@example.com")
    end

    context "when email is not present" do
      it "returns nil" do
        email_content = "Nome: João\nTelefone: (11) 91234-5678"
        parser = described_class.new(
          email_content,
          from_email: "loja@fornecedorA.com",
          to_email: "vendas@suaempresa.com",
          subject: "Test"
        )

        expect(parser.send(:extract_email)).to be_nil
      end
    end
  end

  describe "#extract_phone" do
    context "when phone has parentheses" do
      it "extracts the phone correctly" do
        email_content = "Nome: João\nE-mail: joao@example.com\nTelefone: (11) 91234-5678"
        parser = described_class.new(
          email_content,
          from_email: "loja@fornecedorA.com",
          to_email: "vendas@suaempresa.com",
          subject: "Test"
        )

        expect(parser.send(:extract_phone)).to eq("(11) 91234-5678")
      end
    end

    context "when phone does not have parentheses" do
      it "extracts the phone correctly" do
        email_content = "Nome: Maria\nE-mail: maria@example.com\nTelefone: 21 99876-5432"
        parser = described_class.new(
          email_content,
          from_email: "loja@fornecedorA.com",
          to_email: "vendas@suaempresa.com",
          subject: "Test"
        )

        expect(parser.send(:extract_phone)).to eq("21 99876-5432")
      end
    end

    context "when phone is not present" do
      it "returns nil" do
        email_content = "Nome: João\nE-mail: joao@example.com"
        parser = described_class.new(
          email_content,
          from_email: "loja@fornecedorA.com",
          to_email: "vendas@suaempresa.com",
          subject: "Test"
        )

        expect(parser.send(:extract_phone)).to be_nil
      end
    end
  end

  describe "#extract_product_code" do
    context "when product code is in the body with 'produto de código'" do
      it "extracts the product code correctly" do
        email_content = "Gostaria de solicitar informações sobre o produto de código ABC123."
        parser = described_class.new(
          email_content,
          from_email: "loja@fornecedorA.com",
          to_email: "vendas@suaempresa.com",
          subject: "Test"
        )

        expect(parser.send(:extract_product_code)).to eq("ABC123")
      end
    end

    context "when product code is in the body with 'Produto'" do
      it "extracts the product code correctly" do
        email_content = "Estou interessado no Produto XYZ987."
        parser = described_class.new(
          email_content,
          from_email: "loja@fornecedorA.com",
          to_email: "vendas@suaempresa.com",
          subject: "Test"
        )

        expect(parser.send(:extract_product_code)).to eq("XYZ987")
      end
    end

    context "when product code is in the subject" do
      it "extracts the product code from subject" do
        email_content = "Gostaria de informações sobre um produto."
        parser = described_class.new(
          email_content,
          from_email: "loja@fornecedorA.com",
          to_email: "vendas@suaempresa.com",
          subject: "Pedido de orçamento - Produto ABC123"
        )

        expect(parser.send(:extract_product_code)).to eq("ABC123")
      end
    end

    context "when product code is not present" do
      it "returns nil" do
        email_content = "Gostaria de informações."
        parser = described_class.new(
          email_content,
          from_email: "loja@fornecedorA.com",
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
        Olá equipe,

        Gostaria de solicitar informações sobre o produto de código ABC123.

        Nome do cliente: João da Silva
        E-mail: joao.silva@example.com
        Telefone: (11) 91234-5678

        Atenciosamente,
        João da Silva
      EMAIL

      parser = described_class.new(
        email_content,
        from_email: "loja@fornecedorA.com",
        to_email: "vendas@suaempresa.com",
        subject: "Pedido de orçamento - Produto ABC123"
      )

      result = parser.call

      expect(result).to eq({
        name: "João da Silva",
        email: "joao.silva@example.com",
        phone: "(11) 91234-5678",
        product_code: "ABC123",
        subject: "Pedido de orçamento - Produto ABC123"
      })
    end

    context "with real email file (email1.eml)" do
      it "extracts all data correctly" do
        email_content = read_email_file("email1.eml")
        parsed = parse_email_file(email_content)

        parser = described_class.new(
          parsed[:body],
          from_email: parsed[:from_email],
          to_email: parsed[:to_email],
          subject: parsed[:subject]
        )

        result = parser.call

        expect(result[:name]).to eq("João da Silva")
        expect(result[:email]).to eq("joao.silva@example.com")
        expect(result[:phone]).to eq("(11) 91234-5678")
        expect(result[:product_code]).to eq("ABC123")
        expect(result[:subject]).to eq("Pedido de orçamento - Produto ABC123")
      end
    end

    context "with real email file (email2.eml)" do
      it "extracts all data correctly" do
        email_content = read_email_file("email2.eml")
        parsed = parse_email_file(email_content)

        parser = described_class.new(
          parsed[:body],
          from_email: parsed[:from_email],
          to_email: parsed[:to_email],
          subject: parsed[:subject]
        )

        result = parser.call

        expect(result[:name]).to eq("Maria Oliveira")
        expect(result[:email]).to eq("maria.oliveira@example.com")
        expect(result[:phone]).to eq("21 99876-5432")
        expect(result[:product_code]).to eq("XYZ987")
        expect(result[:subject]).to eq("Interesse no produto XYZ987")
      end
    end

    context "with real email file (email3.eml) - missing phone" do
      it "extracts data correctly (without phone)" do
        email_content = read_email_file("email3.eml")
        parsed = parse_email_file(email_content)

        parser = described_class.new(
          parsed[:body],
          from_email: parsed[:from_email],
          to_email: parsed[:to_email],
          subject: parsed[:subject]
        )

        result = parser.call

        expect(result[:name]).to eq("Pedro Santos")
        expect(result[:email]).to eq("pedro.santos@example.com")
        expect(result[:phone]).to be_nil
        expect(result[:product_code]).to eq("LMN456")
        expect(result[:subject]).to eq("Solicitação de cotação - Produto LMN456")
      end
    end
  end
end
