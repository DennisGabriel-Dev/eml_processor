require "rails_helper"

RSpec.describe Processors::EmailProcessor do
  describe "#call" do
    let(:email_content) do
      <<~EMAIL
        Olá equipe,

        Gostaria de solicitar informações sobre o produto de código ABC123.

        Nome do cliente: João Silva
        E-mail: joao.silva@example.com
        Telefone: (11) 98765-4321
      EMAIL
    end

    let(:from_email) { "loja@fornecedorA.com" }
    let(:to_email) { "vendas@suaempresa.com" }
    let(:subject) { "Pedido de orçamento - Produto ABC123" }

    context "quando o email source existe" do
      let!(:email_source) do
        EmailSource.find_or_create_by!(email: from_email) do |source|
          source.name = "Fornecedor A"
          source.parser_class_name = "Parsers::FornecedorAParser"
        end
      end

      it "encontra o email source e processa com o parser correto" do
        result = described_class.call(
          email_content,
          from_email: from_email,
          to_email: to_email,
          subject: subject
        )

        expect(result).to be_a(Hash)
        expect(result[:name]).to eq("João Silva")
        expect(result[:email]).to eq("joao.silva@example.com")
        expect(result[:phone]).to eq("(11) 98765-4321")
        expect(result[:product_code]).to eq("ABC123")
        expect(result[:subject]).to eq(subject)
      end

      it "usa o parser correto baseado no email source" do
        expect_any_instance_of(Parsers::FornecedorAParser).to receive(:call).and_call_original

        described_class.call(
          email_content,
          from_email: from_email,
          to_email: to_email,
          subject: subject
        )
      end
    end

    context "quando o email source não existe" do
      it "lança UnsupportedEmailSourceException" do
        expect {
          described_class.call(
            email_content,
            from_email: "email@inexistente.com",
            to_email: to_email,
            subject: subject
          )
        }.to raise_error(UnsupportedEmailSourceException, /email@inexistente.com/)
      end
    end

    context "com diferentes parsers" do
      let(:parceiro_b_content) do
        <<~EMAIL
          Olá,

          Nome completo: Maria Santos
          E-mail de contato: maria.santos@example.com
          Telefone: (21) 99999-8888
          Código do produto: XYZ789
        EMAIL
      end

      let!(:fornecedor_a_source) do
        EmailSource.find_or_create_by!(email: "loja@fornecedorA.com") do |source|
          source.name = "Fornecedor A"
          source.parser_class_name = "Parsers::FornecedorAParser"
        end
      end

      let!(:parceiro_b_source) do
        EmailSource.find_or_create_by!(email: "contato@parceiroB.com") do |source|
          source.name = "Parceiro B"
          source.parser_class_name = "Parsers::ParceiroBParser"
        end
      end

      it "usa FornecedorAParser para emails do Fornecedor A" do
        result = described_class.call(
          email_content,
          from_email: "loja@fornecedorA.com",
          to_email: to_email,
          subject: subject
        )

        expect(result[:name]).to eq("João Silva")
        expect(result[:product_code]).to eq("ABC123")
      end

      it "usa ParceiroBParser para emails do Parceiro B" do
        result = described_class.call(
          parceiro_b_content,
          from_email: "contato@parceiroB.com",
          to_email: to_email,
          subject: "Consulta sobre produto"
        )

        expect(result[:name]).to eq("Maria Santos")
        expect(result[:email]).to eq("maria.santos@example.com")
        expect(result[:product_code]).to eq("XYZ789")
      end
    end
  end
end
