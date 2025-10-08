require 'rails_helper'

RSpec.describe "ProcessingLogs", type: :request do
  describe "GET /processing_logs" do
    it "returns http success" do
      get processing_logs_path
      expect(response).to have_http_status(:success)
    end

    it "displays success logs" do
      ProcessingLog.create!(
        filename: 'test_success.eml',
        sender: 'test@example.com',
        status: :success,
        extracted_data: { name: 'Test User', email: 'user@example.com' }
      )

      get processing_logs_path
      expect(response.body).to include('test_success.eml')
      expect(response.body).to include('test@example.com')
    end

    it "displays failure logs" do
      ProcessingLog.create!(
        filename: 'test_error.eml',
        sender: 'error@example.com',
        status: :failure,
        error_message: 'No contact information found'
      )

      get processing_logs_path
      expect(response.body).to include('test_error.eml')
      expect(response.body).to include('No contact information found')
    end

    it "shows empty state when no logs" do
      ProcessingLog.destroy_all

      get processing_logs_path
      expect(response.body).to include('No processing logs yet')
    end

    it "displays both success and failure logs" do
      ProcessingLog.create!(
        filename: 'success.eml',
        sender: 'success@example.com',
        status: :success
      )
      ProcessingLog.create!(
        filename: 'failure.eml',
        sender: 'failure@example.com',
        status: :failure,
        error_message: 'Test error'
      )

      get processing_logs_path
      expect(response.body).to include('success.eml')
      expect(response.body).to include('failure.eml')
    end
  end
end
