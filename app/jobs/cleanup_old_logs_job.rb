class CleanupOldLogsJob < ApplicationJob
  queue_as :default

  def perform(days = 90)
    cutoff_date = days.days.ago
    deleted_count = ProcessingLog.where("created_at < ?", cutoff_date).delete_all

    Rails.logger.info "Cleaned up #{deleted_count} logs older than #{days} days"
  end
end
