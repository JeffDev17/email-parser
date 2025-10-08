require 'rails_helper'

RSpec.describe CleanupOldLogsJob, type: :job do
  describe '#perform' do
    let!(:old_log) do
      ProcessingLog.create!(
        filename: 'old_email.eml',
        sender: 'old@example.com',
        status: :success,
        extracted_data: { name: 'Old User' },
        created_at: 100.days.ago
      )
    end

    let!(:recent_log) do
      ProcessingLog.create!(
        filename: 'recent_email.eml',
        sender: 'recent@example.com',
        status: :success,
        extracted_data: { name: 'Recent User' },
        created_at: 30.days.ago
      )
    end

    let!(:very_recent_log) do
      ProcessingLog.create!(
        filename: 'very_recent_email.eml',
        sender: 'very_recent@example.com',
        status: :success,
        extracted_data: { name: 'Very Recent User' },
        created_at: 1.day.ago
      )
    end

    context 'with default 90 days retention' do
      it 'deletes logs older than 90 days' do
        expect {
          described_class.new.perform
        }.to change(ProcessingLog, :count).by(-1)
      end

      it 'keeps logs newer than 90 days' do
        described_class.new.perform

        expect(ProcessingLog.exists?(recent_log.id)).to be true
        expect(ProcessingLog.exists?(very_recent_log.id)).to be true
      end

      it 'deletes the correct old log' do
        described_class.new.perform

        expect(ProcessingLog.exists?(old_log.id)).to be false
      end

      it 'logs the cleanup operation' do
        expect(Rails.logger).to receive(:info).with(/Cleaned up 1 logs older than 90 days/)

        described_class.new.perform
      end
    end

    context 'with custom retention days' do
      it 'deletes logs older than specified days' do
        expect {
          described_class.new.perform(60)
        }.to change(ProcessingLog, :count).by(-1)

        expect(ProcessingLog.exists?(old_log.id)).to be false
        expect(ProcessingLog.exists?(recent_log.id)).to be true
      end

      it 'deletes multiple logs when retention is low' do
        expect {
          described_class.new.perform(20)
        }.to change(ProcessingLog, :count).by(-2)

        expect(ProcessingLog.exists?(old_log.id)).to be false
        expect(ProcessingLog.exists?(recent_log.id)).to be false
        expect(ProcessingLog.exists?(very_recent_log.id)).to be true
      end

      it 'logs custom retention period' do
        expect(Rails.logger).to receive(:info).with(/Cleaned up 2 logs older than 20 days/)

        described_class.new.perform(20)
      end
    end

    context 'when no old logs exist' do
      before do
        ProcessingLog.destroy_all

        ProcessingLog.create!(
          filename: 'new_email.eml',
          sender: 'new@example.com',
          status: :success,
          extracted_data: { name: 'New User' },
          created_at: 1.day.ago
        )
      end

      it 'does not delete any logs' do
        expect {
          described_class.new.perform
        }.not_to change(ProcessingLog, :count)
      end

      it 'logs zero deletions' do
        expect(Rails.logger).to receive(:info).with(/Cleaned up 0 logs older than 90 days/)

        described_class.new.perform
      end
    end

    context 'with edge cases' do
      it 'handles exactly 90 days old log' do
        exactly_90_days = ProcessingLog.create!(
          filename: 'exactly_90.eml',
          sender: 'edge@example.com',
          status: :success,
          extracted_data: { name: 'Edge Case' },
          created_at: 90.days.ago + 1.second
        )

        described_class.new.perform(90)

        expect(ProcessingLog.exists?(exactly_90_days.id)).to be true
      end

      it 'handles logs with errors' do
        error_log = ProcessingLog.create!(
          filename: 'error_email.eml',
          sender: 'error@example.com',
          status: :failure,
          error_message: 'Test error',
          created_at: 100.days.ago
        )

        expect {
          described_class.new.perform
        }.to change(ProcessingLog, :count).by(-2)

        expect(ProcessingLog.exists?(error_log.id)).to be false
      end
    end
  end

  describe 'job enqueueing' do
    it 'enqueues the job' do
      expect {
        described_class.perform_later
      }.to have_enqueued_job(described_class)
    end

    it 'enqueues with custom days parameter' do
      expect {
        described_class.perform_later(30)
      }.to have_enqueued_job(described_class).with(30)
    end

    it 'is in default queue' do
      expect(described_class.new.queue_name).to eq('default')
    end
  end
end
