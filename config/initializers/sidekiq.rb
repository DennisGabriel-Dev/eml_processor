# Sidekiq configuration
# Redis URL is configured via REDIS_URL environment variable
# Default: redis://localhost:6379/0

unless Rails.env.test?
  Sidekiq.configure_server do |config|
    config.redis = { url: ENV.fetch("REDIS_URL", "redis://localhost:6379/0") }

    # Carrega jobs periódicos do sidekiq-cron
    require "sidekiq/cron/web" if defined?(Sidekiq::Cron)
  end

  Sidekiq.configure_client do |config|
    config.redis = { url: ENV.fetch("REDIS_URL", "redis://localhost:6379/0") }
  end
end
