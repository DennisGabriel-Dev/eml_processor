if defined?(Sidekiq) && !Rails.env.test?
  if Sidekiq.server?
    require "sidekiq/cron/job"

    Sidekiq.configure_server do |config|
      # Cria o job periódico apenas se ainda não existir
      unless Sidekiq::Cron::Job.find("Cleanup Processing Logs - Daily")
        Sidekiq::Cron::Job.create(
          name: "Cleanup Processing Logs - Daily",
          cron: "0 0 * * *", # Roda todo dia às 00:00 da manhã
          class: "CleanupProcessingLogsJob",
          queue: "default"
        )
      end
    end
  end
end
