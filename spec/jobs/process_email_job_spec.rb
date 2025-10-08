require 'rails_helper'

RSpec.describe ProcessEmailJob, type: :job do
  describe '#perform' do
    let(:original_file) { Rails.root.join('emails/email1.eml').to_s }
    let(:temp_file) { Rails.root.join('tmp/test_email_job.eml').to_s }

    before do
      FileUtils.mkdir_p(Rails.root.join('tmp'))
      FileUtils.cp(original_file, temp_file) if File.exist?(original_file)
    end

    after do
      File.delete(temp_file) if File.exist?(temp_file)
    end

    it 'calls EmailProcessor.process with file path' do
      expect(EmailProcessor).to receive(:process).with(temp_file)

      described_class.new.perform(temp_file)
    end

    it 'processes a valid email successfully' do
      expect {
        described_class.new.perform(temp_file)
      }.to change(Customer, :count).by(1)
    end

    it 'deletes the temp file after processing' do
      temp_file2 = Rails.root.join('tmp/test_email_delete.eml').to_s
      FileUtils.cp(original_file, temp_file2)

      expect(File.exist?(temp_file2)).to be true

      described_class.new.perform(temp_file2)

      expect(File.exist?(temp_file2)).to be false
    end

    it 'deletes the temp file even if processing fails' do
      temp_file_error = Rails.root.join('tmp/test_error_delete.eml').to_s
      FileUtils.cp(Rails.root.join('emails/error1.eml'), temp_file_error)

      expect(File.exist?(temp_file_error)).to be true

      described_class.new.perform(temp_file_error)

      expect(File.exist?(temp_file_error)).to be false
    end

    it 'handles non-existent files gracefully' do
      expect {
        described_class.new.perform('non_existent_file.eml')
      }.not_to raise_error
    end
  end

  describe 'job enqueueing' do
    it 'enqueues the job' do
      expect {
        described_class.perform_later(Rails.root.join('emails/email1.eml').to_s)
      }.to have_enqueued_job(described_class).with(Rails.root.join('emails/email1.eml').to_s)
    end

    it 'uses the default queue' do
      expect(described_class.new.queue_name).to eq('default')
    end
  end
end
