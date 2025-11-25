require "rails_helper"

RSpec.describe CleanupProcessingLogsJob, type: :job do
  describe "#perform" do
    let!(:email_file_old) do
      EmailFile.create!(
        from_email: "loja@fornecedorA.com",
        to_email: "vendas@suaempresa.com",
        original_subject: "Teste",
        status: :completed
      )
    end

    let!(:email_file_recent) do
      EmailFile.create!(
        from_email: "loja@fornecedorA.com",
        to_email: "vendas@suaempresa.com",
        original_subject: "Teste",
        status: :completed
      )
    end

    let!(:email_file_very_recent) do
      EmailFile.create!(
        from_email: "loja@fornecedorA.com",
        to_email: "vendas@suaempresa.com",
        original_subject: "Teste",
        status: :completed
      )
    end

    let!(:old_log) do
      ProcessingLog.create!(
        email_file: email_file_old,
        parser_used: "Parsers::FornecedorAParser",
        success: true,
        extracted_data: {},
        created_at: 31.days.ago
      )
    end

    let!(:recent_log) do
      ProcessingLog.create!(
        email_file: email_file_recent,
        parser_used: "Parsers::FornecedorAParser",
        success: true,
        extracted_data: {},
        created_at: 10.days.ago
      )
    end

    let!(:very_recent_log) do
      ProcessingLog.create!(
        email_file: email_file_very_recent,
        parser_used: "Parsers::FornecedorAParser",
        success: true,
        extracted_data: {},
        created_at: 1.day.ago
      )
    end

    context "com período padrão (30 dias)" do
      it "remove logs mais antigos que 30 dias" do
        expect {
          described_class.new.perform
        }.to change(ProcessingLog, :count).by(-1)

        expect(ProcessingLog.exists?(old_log.id)).to be false
        expect(ProcessingLog.exists?(recent_log.id)).to be true
        expect(ProcessingLog.exists?(very_recent_log.id)).to be true
      end

      it "retorna o número de logs removidos" do
        result = described_class.new.perform
        expect(result).to eq(1)
      end
    end

    context "com período customizado" do
      it "remove logs mais antigos que o período especificado" do
        ProcessingLog.delete_all

        email_file_custom_old = EmailFile.create!(
          from_email: "loja@fornecedorA.com",
          to_email: "vendas@suaempresa.com",
          original_subject: "Teste Custom Old",
          status: :completed
        )

        email_file_custom_recent = EmailFile.create!(
          from_email: "loja@fornecedorA.com",
          to_email: "vendas@suaempresa.com",
          original_subject: "Teste Custom Recent",
          status: :completed
        )

        email_file_custom_very_recent = EmailFile.create!(
          from_email: "loja@fornecedorA.com",
          to_email: "vendas@suaempresa.com",
          original_subject: "Teste Custom Very Recent",
          status: :completed
        )

        custom_old_log = ProcessingLog.create!(
          email_file: email_file_custom_old,
          parser_used: "Parsers::FornecedorAParser",
          success: true,
          extracted_data: {},
          created_at: 20.days.ago
        )

        custom_recent_log = ProcessingLog.create!(
          email_file: email_file_custom_recent,
          parser_used: "Parsers::FornecedorAParser",
          success: true,
          extracted_data: {},
          created_at: 15.days.ago
        )

        custom_very_recent_log = ProcessingLog.create!(
          email_file: email_file_custom_very_recent,
          parser_used: "Parsers::FornecedorAParser",
          success: true,
          extracted_data: {},
          created_at: 1.day.ago
        )

        expect {
          described_class.new.perform(12) # 12 dias - remove custom_old_log (20 dias) e custom_recent_log (15 dias)
        }.to change(ProcessingLog, :count).by(-2)

        expect(ProcessingLog.exists?(custom_old_log.id)).to be false
        expect(ProcessingLog.exists?(custom_recent_log.id)).to be false
        expect(ProcessingLog.exists?(custom_very_recent_log.id)).to be true
      end
    end

    context "quando não há logs para remover" do
      before do
        ProcessingLog.delete_all
      end

      it "não remove nada e retorna 0" do
        expect {
          result = described_class.new.perform
          expect(result).to eq(0)
        }.not_to change(ProcessingLog, :count)
      end
    end
  end
end
