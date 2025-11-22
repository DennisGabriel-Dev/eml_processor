class ProcessingLogsController < ApplicationController
  before_action :set_processing_log, only: [ :show ]

  def index
    @processing_logs = ProcessingLog.includes(:email_file, :customer)
                                   .order(created_at: :desc)
                                   .limit(50)
  end

  def show
  end

  private

  def set_processing_log
    @processing_log = ProcessingLog.find(params[:id])
  end
end
