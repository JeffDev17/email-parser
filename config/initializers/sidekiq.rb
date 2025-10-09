redis_url = ENV.fetch("REDIS_URL", "redis://localhost:6379/0")

Sidekiq.configure_server do |config|
  config.redis = { url: redis_url }

  config.on(:startup) do
    Sidekiq::Cron::Job.create(
      name: "Cleanup old logs - daily at 2am",
      cron: "0 2 * * *",
      class: "CleanupOldLogsJob"
    )
  end
end

Sidekiq.configure_client do |config|
  config.redis = { url: redis_url }
end
