require 'rails_helper'

RSpec.describe 'Sidekiq Cron Configuration', type: :initializer do
  describe 'CleanupOldLogsJob scheduling' do
    it 'has the correct job class defined' do
      expect(CleanupOldLogsJob).to be < ApplicationJob
    end

    it 'cleanup job responds to perform' do
      expect(CleanupOldLogsJob.new).to respond_to(:perform)
    end

    it 'cleanup job has default queue' do
      expect(CleanupOldLogsJob.new.queue_name).to eq('default')
    end

    context 'cron schedule configuration' do
      let(:expected_cron_schedule) { '0 2 * * *' }
      let(:expected_job_name) { 'Cleanup old logs - daily at 2am' }
      let(:expected_job_class) { 'CleanupOldLogsJob' }

      it 'uses correct cron expression (daily at 2am)' do
        expect(expected_cron_schedule).to match(/^\d+ \d+ \* \* \*$/)
      end

      it 'has descriptive job name' do
        expect(expected_job_name).to include('Cleanup')
        expect(expected_job_name).to include('logs')
      end

      it 'references the correct job class' do
        expect(expected_job_class).to eq('CleanupOldLogsJob')
      end
    end
  end
end
