require 'rails_helper'

RSpec.describe EmailProcessor do
  describe '.process' do
    context 'with valid email from Fornecedor A' do
      let(:file_path) { Rails.root.join('emails/email1.eml').to_s }

      it 'returns success' do
        result = described_class.process(file_path)

        expect(result[:success]).to be true
        expect(result[:customer]).to be_a(Customer)
      end

      it 'creates a customer' do
        expect {
          described_class.process(file_path)
        }.to change(Customer, :count).by(1)
      end

      it 'creates a success log' do
        expect {
          described_class.process(file_path)
        }.to change(ProcessingLog, :count).by(1)

        log = ProcessingLog.last
        expect(log.status).to eq('success')
        expect(log.filename).to eq('email1.eml')
        expect(log.sender).to eq('loja@fornecedorA.com')
        expect(log.extracted_data).to be_present
      end

      it 'stores extracted data in log' do
        described_class.process(file_path)

        log = ProcessingLog.last
        expect(log.extracted_data['name']).to eq('João da Silva')
        expect(log.extracted_data['email']).to eq('joao.silva@example.com')
        expect(log.extracted_data['product_code']).to eq('ABC123')
      end

      it 'attaches email file to customer' do
        result = described_class.process(file_path)
        customer = result[:customer]

        expect(customer.email_file).to be_attached
        expect(customer.email_file.filename.to_s).to eq('email1.eml')
      end
    end

    context 'with valid email from Parceiro B' do
      let(:file_path) { Rails.root.join('emails/email4.eml').to_s }

      it 'returns success' do
        result = described_class.process(file_path)

        expect(result[:success]).to be true
        expect(result[:customer]).to be_a(Customer)
      end

      it 'creates a customer' do
        expect {
          described_class.process(file_path)
        }.to change(Customer, :count).by(1)
      end

      it 'creates a success log' do
        expect {
          described_class.process(file_path)
        }.to change(ProcessingLog, :count).by(1)

        log = ProcessingLog.last
        expect(log.status).to eq('success')
        expect(log.sender).to eq('contato@parceiroB.com')
      end
    end

    context 'with email without contact information' do
      let(:file_path) { Rails.root.join('emails/error1.eml').to_s }

      it 'returns failure' do
        result = described_class.process(file_path)

        expect(result[:success]).to be false
        expect(result[:error]).to be_present
      end

      it 'does not create a customer' do
        expect {
          described_class.process(file_path)
        }.not_to change(Customer, :count)
      end

      it 'creates a failure log' do
        expect {
          described_class.process(file_path)
        }.to change(ProcessingLog, :count).by(1)

        log = ProcessingLog.last
        expect(log.status).to eq('failure')
        expect(log.error_message).to include('No contact information found')
      end

      it 'includes error message in result' do
        result = described_class.process(file_path)

        expect(result[:error]).to include('No contact information found')
      end
    end

    context 'with email from unknown sender' do
      let(:file_path) { Rails.root.join('emails/error3.eml').to_s }

      it 'returns failure' do
        result = described_class.process(file_path)

        expect(result[:success]).to be false
      end

      it 'does not create a customer' do
        expect {
          described_class.process(file_path)
        }.not_to change(Customer, :count)
      end

      it 'creates a failure log with appropriate error' do
        expect {
          described_class.process(file_path)
        }.to change(ProcessingLog, :count).by(1)

        log = ProcessingLog.last
        expect(log.status).to eq('failure')
        expect(log.error_message).to include('No parser found')
      end
    end

    context 'with all test emails' do
      let(:success_files) do
        [ 'emails/email1.eml', 'emails/email2.eml', 'emails/email3.eml',
         'emails/email4.eml', 'emails/email5.eml', 'emails/email6.eml' ]
      end

      let(:failure_files) do
        [ 'emails/error1.eml', 'emails/error2.eml', 'emails/error3.eml' ]
      end

      it 'processes all success emails correctly' do
        success_files.each do |file|
          result = described_class.process(file)
          expect(result[:success]).to be(true), "Expected #{file} to succeed"
        end
      end

      it 'processes all failure emails correctly' do
        failure_files.each do |file|
          result = described_class.process(file)
          expect(result[:success]).to be(false), "Expected #{file} to fail"
        end
      end

      it 'creates correct number of customers' do
        expect {
          (success_files + failure_files).each do |file|
            described_class.process(file)
          end
        }.to change(Customer, :count).by(6)
      end

      it 'creates logs for all emails' do
        expect {
          (success_files + failure_files).each do |file|
            described_class.process(file)
          end
        }.to change(ProcessingLog, :count).by(9)
      end
    end
  end

  describe 'parser selection' do
    it 'uses SupplierAParser for fornecedorA.com' do
      file_path = Rails.root.join('emails/email1.eml').to_s

      expect(Parsers::SupplierAParser).to receive(:can_handle?).and_call_original
      described_class.process(file_path)
    end

    it 'uses PartnerBParser for parceiroB.com' do
      file_path = Rails.root.join('emails/email4.eml').to_s

      expect(Parsers::PartnerBParser).to receive(:can_handle?).and_call_original
      described_class.process(file_path)
    end
  end

  describe 'error handling' do
    it 'handles malformed email files gracefully' do
      file_path = 'spec/fixtures/invalid.eml'
      File.write(file_path, 'This is not a valid email')

      result = described_class.process(file_path)

      expect(result[:success]).to be false
      expect(result[:error]).to be_present

      File.delete(file_path) if File.exist?(file_path)
    end
  end
end
