class ProcessEmailJob < ApplicationJob
  queue_as :default

  def perform(email_file_id)
    Processors::ProcessEmailService.call(email_file_id)
  end
end
