Sidekiq.configure_server do |config|
  config.on(:startup) do
    Sidekiq::Cron::Job.create(
      name: "Cleanup old logs - daily at 2am",
      cron: "0 2 * * *",
      class: "CleanupOldLogsJob"
    )
  end
end
