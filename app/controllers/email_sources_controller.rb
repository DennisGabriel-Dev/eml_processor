class EmailSourcesController < ApplicationController
  before_action :set_email_source, only: [ :show, :edit, :update, :destroy ]

  def index
    @email_sources = EmailSource.order(:name).all
  end

  def show
  end

  def new
    @email_source = EmailSource.new
  end

  def create
    @email_source = EmailSource.new(email_source_params)

    if @email_source.save
      redirect_to @email_source, notice: "Email Source criado com sucesso!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @email_source.update(email_source_params)
      redirect_to @email_source, notice: "Email Source atualizado com sucesso!"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @email_source.destroy
    redirect_to email_sources_path, notice: "Email Source removido com sucesso!"
  end

  private

  def set_email_source
    @email_source = EmailSource.find(params[:id])
  end

  def email_source_params
    params.require(:email_source).permit(:email, :name, :parser_class_name)
  end
end
