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
    @email_file = EmailFile.new(email_file_params)
    @email_file.status = :pending

    if @email_file.save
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
    params.require(:email_file).permit(:file, :from_email, :to_email, :original_subject)
  end

  def set_search
    @q = EmailFile.ransack(params[:q])
  end
end
