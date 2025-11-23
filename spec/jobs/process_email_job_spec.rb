require "rails_helper"

RSpec.describe ProcessEmailJob, type: :job do
  describe "#perform" do
    let(:email_source) do
      EmailSource.find_or_create_by!(email: "loja@fornecedorA.com") do |source|
        source.name = "Fornecedor A"
        source.parser_class_name = "Parsers::FornecedorAParser"
      end
    end

    let!(:email_file) do
      EmailFile.create!(
        from_email: "loja@fornecedorA.com",
        to_email: "vendas@suaempresa.com",
        original_subject: "Pedido de orçamento - Produto ABC123",
        status: :pending
      )
    end

    let(:eml_content) do
      <<~EML
        From: loja@fornecedorA.com
        To: vendas@suaempresa.com
        Subject: Pedido de orçamento - Produto ABC123

        Olá equipe,

        Gostaria de solicitar informações sobre o produto de código ABC123.

        Nome do cliente: João da Silva
        E-mail: joao.silva@example.com
        Telefone: (11) 91234-5678

        Atenciosamente,
        João da Silva
      EML
    end

    before do
      email_source
      email_file.file.attach(
        io: StringIO.new(eml_content),
        filename: "email.eml",
        content_type: "message/rfc822"
      )
      email_file.update!(
        status: :pending
      )
    end

    context "when processing is successful" do
      it "processes the email and creates customer" do
        expect {
          job = described_class.new
          job.perform(email_file.id)
        }.to change(Customer, :count).by(1)
          .and change(ProcessingLog, :count).by(1)

        email_file.reload
        expect(email_file.status).to eq("completed")

        customer = Customer.last
        expect(customer.name).to eq("João da Silva")
        expect(customer.email).to eq("joao.silva@example.com")
        expect(customer.phone).to eq("(11) 91234-5678")
        expect(customer.product_code).to eq("ABC123")

        processing_log = ProcessingLog.last
        expect(processing_log.success).to be true
        expect(processing_log.customer).to eq(customer)
        expect(processing_log.parser_used).to eq("Parsers::FornecedorAParser")
        expect(processing_log.extracted_data).to be_present
      end

      context "when email has no contact information" do
        let(:eml_content) do
          <<~EML
            From: loja@fornecedorA.com
            To: vendas@suaempresa.com
            Subject: Test

            Nome: Teste
            Produto: ABC123
          EML
        end

        it "does not create customer but creates processing log" do
          initial_customer_count = Customer.count
          initial_log_count = ProcessingLog.count

          described_class.new.perform(email_file.id)

          expect(Customer.count).to eq(initial_customer_count)
          expect(ProcessingLog.count).to eq(initial_log_count + 1)

          processing_log = ProcessingLog.last
          expect(processing_log.success).to be true
          expect(processing_log.customer).to be_nil
        end
      end
    end

    context "when processing fails" do
      before do
        allow(Processors::EmailProcessor).to receive(:call).and_raise(StandardError.new("Processing error"))
      end

      it "updates email_file status to failed and creates error log" do
        customer_count_before = Customer.count

        expect {
          expect {
            described_class.new.perform(email_file.id)
          }.to raise_error(StandardError)
        }.to change(ProcessingLog, :count).by(1)

        expect(Customer.count).to eq(customer_count_before)

        email_file.reload
        expect(email_file.status).to eq("failed")

        processing_log = ProcessingLog.last
        expect(processing_log.success).to be false
        expect(processing_log.error_message).to eq("Processing error")
      end
    end

    context "when email source is not found" do
      before do
        email_file.update!(status: "pending")
        email_file.file.attach(
          io: StringIO.new(eml_content),
          filename: "email.eml",
          content_type: "message/rfc822"
        )
        email_file.reload
        email_source.destroy
      end

      it "raises UnsupportedEmailSourceException" do
        expect {
          described_class.new.perform(email_file.id)
        }.to raise_error(UnsupportedEmailSourceException)
          .and change(ProcessingLog, :count).by(1)

        email_file.reload
        expect(email_file.status).to eq("failed")
      end
    end
  end
end
