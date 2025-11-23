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

  def create
    @email_file = EmailFile.new
    @email_file.status = :pending

    if params[:email_file][:file].present?
      uploaded_file = params[:email_file][:file]
      begin
        eml_content = uploaded_file.read
        eml_content = eml_content.force_encoding("UTF-8")
        @email_file.from_email = extract_header(eml_content, "From")
        @email_file.to_email = extract_header(eml_content, "To")
        @email_file.original_subject = extract_header(eml_content, "Subject")
        uploaded_file.rewind
      rescue => e
        @email_file.errors.add(:file, "Erro ao ler arquivo: #{e.message}")
        render :new, status: :unprocessable_entity
        return
      end
    end

    if @email_file.save
      if params[:email_file][:file].present?
        @email_file.file.attach(params[:email_file][:file])
      end

      ProcessEmailJob.perform_later(@email_file.id)

      redirect_to @email_file, notice: "Arquivo enviado com sucesso! O processamento foi iniciado."
    else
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

  def extract_header(content, header_name)
    match = content.match(/^#{header_name}:\s*(.+)$/i)
    match ? match[1].strip : nil
  end

  def set_search
    @q = EmailFile.ransack(params[:q])
  end
end
