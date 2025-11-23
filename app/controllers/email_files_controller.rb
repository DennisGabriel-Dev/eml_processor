class EmailFilesController < ApplicationController
  before_action :set_email_file, only: [ :show ]
  before_action :set_search, only: [ :index ]

  def index
    @email_files = EmailFile.ransack(params[:q]).result(distinct: true)
    @email_files = @email_files.order(created_at: :desc).limit(50)
  end

  def show
  end

  def new
    @email_file = EmailFile.new
  end

  def batch_new; end

  def batch_create
    files = params[:email_files] || []
    files = [ files ] unless files.is_a?(Array)

    results = files.map { |file| process_single_file(file) }

    successful = results.select { |r| r[:success] }
    failed = results.reject { |r| r[:success] }

    if successful.any?
      notice_message = "#{successful.count} arquivo(s) enviado(s) com sucesso! O processamento foi iniciado."
      if failed.any?
        errors = failed.map { |r| r[:error] }.compact
        notice_message += " Erros: #{errors.join('; ')}" if errors.any?
      end
      redirect_to email_files_path, notice: notice_message
    else
      errors = failed.map { |r| r[:error] }.compact
      flash.now[:alert] = "Nenhum arquivo foi processado. Erros: #{errors.join('; ')}"
      render :batch_new, status: :unprocessable_entity
    end
  end

  def create
    uploaded_file = params[:email_file][:file]

    result = process_single_file(uploaded_file)

    if result[:success]
      redirect_to result[:email_file], notice: "Arquivo enviado com sucesso! O processamento foi iniciado."
    else
      @email_file = result[:email_file]
      render :new, status: :unprocessable_entity
    end
  end

  private

  def set_email_file
    @email_file = EmailFile.find(params[:id])
  end

  def email_file_params
    params.require(:email_file).permit(:file)
  end

  def process_single_file(uploaded_file)
    return { success: false, email_file: EmailFile.new, error: "Arquivo não fornecido" } unless uploaded_file.present?

    email_file = EmailFile.new
    email_file.status = :pending

    begin
      eml_content = uploaded_file.read
      eml_content = eml_content.force_encoding("UTF-8")

      email_file.from_email = extract_header(eml_content, "From")
      email_file.to_email = extract_header(eml_content, "To")
      email_file.original_subject = extract_header(eml_content, "Subject")

      uploaded_file.rewind

      if email_file.save
        email_file.file.attach(uploaded_file)
        ProcessEmailJob.perform_later(email_file.id)

        { success: true, email_file: email_file }
      else
        error_msg = "Erro ao salvar: #{email_file.errors.full_messages.join(', ')}"
        email_file.errors.add(:file, error_msg)
        { success: false, email_file: email_file, error: error_msg }
      end
    rescue => e
      error_msg = "Erro ao processar arquivo: #{e.message}"
      email_file.errors.add(:file, error_msg)
      { success: false, email_file: email_file, error: error_msg }
    end
  end

  def extract_header(content, header_name)
    match = content.match(/^#{header_name}:\s*(.+)$/i)
    match ? match[1].strip : nil
  end

  def set_search
    @q = EmailFile.ransack(params[:q])
  end
end
