require 'rails_helper'

RSpec.describe "Emails", type: :request do
  describe "GET /emails/new" do
    it "returns http success" do
      get new_email_path
      expect(response).to have_http_status(:success)
    end

    it "renders the upload form" do
      get new_email_path
      expect(response.body).to include('Upload Email')
    end
  end

  describe "POST /emails" do
    let(:valid_file) do
      Rack::Test::UploadedFile.new(Rails.root.join('emails/email1.eml'), 'message/rfc822')
    end

    context "with valid file" do
      it "enqueues ProcessEmailJob" do
        expect {
          post emails_path, params: { email_files: [ valid_file ] }
        }.to have_enqueued_job(ProcessEmailJob)
      end

      it "redirects to customers path" do
        post emails_path, params: { email_files: [ valid_file ] }
        expect(response).to redirect_to(customers_path)
      end

      it "sets success flash message" do
        post emails_path, params: { email_files: [ valid_file ] }
        follow_redirect!
        expect(response.body).to include('uploaded successfully')
      end
    end

    context "with multiple files" do
      let(:file1) { Rack::Test::UploadedFile.new(Rails.root.join('emails/email1.eml'), 'message/rfc822') }
      let(:file2) { Rack::Test::UploadedFile.new(Rails.root.join('emails/email2.eml'), 'message/rfc822') }

      it "enqueues ProcessEmailJob for each file" do
        expect {
          post emails_path, params: { email_files: [ file1, file2 ] }
        }.to have_enqueued_job(ProcessEmailJob).exactly(2).times
      end

      it "shows correct count in flash message" do
        post emails_path, params: { email_files: [ file1, file2 ] }
        follow_redirect!
        expect(response.body).to include('2 email(s) uploaded successfully')
      end
    end

    context "without file" do
      it "renders new template with error" do
        post emails_path, params: { email_files: nil }
        expect(response).to have_http_status(:ok)
      end

      it "does not enqueue job" do
        expect {
          post emails_path, params: { email_files: nil }
        }.not_to have_enqueued_job(ProcessEmailJob)
      end
    end
  end
end
