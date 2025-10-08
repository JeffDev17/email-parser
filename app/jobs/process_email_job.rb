class ProcessEmailJob < ApplicationJob
  queue_as :default

  def perform(file_path)
    EmailProcessor.process(file_path)
  ensure
    File.delete(file_path) if File.exist?(file_path)
  end
end
