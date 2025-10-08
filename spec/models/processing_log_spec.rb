require 'rails_helper'

RSpec.describe ProcessingLog, type: :model do
  describe 'validations' do
    it 'is valid with all required attributes' do
      log = ProcessingLog.new(
        filename: 'test.eml',
        sender: 'test@example.com',
        status: :success
      )
      expect(log).to be_valid
    end

    it 'is invalid without filename' do
      log = ProcessingLog.new(
        sender: 'test@example.com',
        status: :success
      )
      expect(log).not_to be_valid
      expect(log.errors[:filename]).to include("can't be blank")
    end

    it 'is invalid without sender' do
      log = ProcessingLog.new(
        filename: 'test.eml',
        status: :success
      )
      expect(log).not_to be_valid
      expect(log.errors[:sender]).to include("can't be blank")
    end

    it 'is invalid without status' do
      log = ProcessingLog.new(
        filename: 'test.eml',
        sender: 'test@example.com'
      )
      expect(log).not_to be_valid
      expect(log.errors[:status]).to include("can't be blank")
    end
  end

  describe 'enums' do
    it 'defines success status' do
      log = ProcessingLog.new(status: :success)
      expect(log.success?).to be true
      expect(log.failure?).to be false
    end

    it 'defines failure status' do
      log = ProcessingLog.new(status: :failure)
      expect(log.failure?).to be true
      expect(log.success?).to be false
    end
  end

  describe 'storing data' do
    it 'stores extracted_data as JSON' do
      log = ProcessingLog.create!(
        filename: 'test.eml',
        sender: 'test@example.com',
        status: :success,
        extracted_data: { name: 'John Doe', email: 'john@example.com' }
      )
      expect(log.extracted_data).to eq({ 'name' => 'John Doe', 'email' => 'john@example.com' })
    end

    it 'stores error_message for failures' do
      log = ProcessingLog.create!(
        filename: 'test.eml',
        sender: 'test@example.com',
        status: :failure,
        error_message: 'No contact information found'
      )
      expect(log.error_message).to eq('No contact information found')
    end
  end
end
