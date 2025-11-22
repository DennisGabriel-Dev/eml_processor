class CustomersController < ApplicationController
  before_action :set_customer, only: [ :show ]

  def index
    @customers = Customer.order(created_at: :desc).limit(50)
  end

  def show
  end

  private

  def set_customer
    @customer = Customer.find(params[:id])
  end
end
