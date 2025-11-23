class CustomersController < ApplicationController
  before_action :set_customer, only: [ :show ]
  before_action :set_search, only: [ :index ]

  def index
    @customers = Customer.ransack(params[:q]).result(distinct: true)
    @customers = @customers.order(created_at: :desc).limit(50)
  end

  def show
  end

  private

  def set_customer
    @customer = Customer.find(params[:id])
  end

  def set_search
    @q = Customer.ransack(params[:q])
  end
end
