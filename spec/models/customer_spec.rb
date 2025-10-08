require 'rails_helper'

RSpec.describe Customer, type: :model do
  describe 'validations' do
    context 'with valid attributes' do
      it 'is valid with name, email, and product_code' do
        customer = Customer.new(
          name: 'João Silva',
          email: 'joao@example.com',
          product_code: 'ABC123'
        )
        expect(customer).to be_valid
      end

      it 'is valid with name, phone, and product_code (without email)' do
        customer = Customer.new(
          name: 'Maria Oliveira',
          phone: '11 91234-5678',
          product_code: 'XYZ987'
        )
        expect(customer).to be_valid
      end

      it 'is valid with both email and phone' do
        customer = Customer.new(
          name: 'Pedro Santos',
          email: 'pedro@example.com',
          phone: '21 99999-8888',
          product_code: 'DEF456'
        )
        expect(customer).to be_valid
      end
    end

    context 'with invalid attributes' do
      it 'is invalid without name' do
        customer = Customer.new(
          email: 'test@example.com',
          product_code: 'ABC123'
        )
        expect(customer).not_to be_valid
        expect(customer.errors[:name]).to include("can't be blank")
      end

      it 'is invalid without product_code' do
        customer = Customer.new(
          name: 'Test User',
          email: 'test@example.com'
        )
        expect(customer).not_to be_valid
        expect(customer.errors[:product_code]).to include("can't be blank")
      end

      it 'is invalid without email AND phone (no contact info)' do
        customer = Customer.new(
          name: 'Test User',
          product_code: 'ABC123'
        )
        expect(customer).not_to be_valid
        expect(customer.errors[:base]).to include("Must have at least email or phone")
      end
    end
  end

  describe '#normalize_phone' do
    it 'removes non-digit characters from phone' do
      customer = Customer.create!(
        name: 'Test',
        phone: '(11) 91234-5678',
        product_code: 'ABC123'
      )
      expect(customer.phone).to eq('5511912345678')
    end

    it 'adds country code 55 if not present' do
      customer = Customer.create!(
        name: 'Test',
        phone: '11912345678',
        product_code: 'ABC123'
      )
      expect(customer.phone).to eq('5511912345678')
    end

    it 'fixes double 55 prefix (5555 -> 55)' do
      customer = Customer.create!(
        name: 'Test',
        phone: '5555119123456',
        product_code: 'ABC123'
      )
      expect(customer.phone).to eq('55119123456')
    end

    it 'does not modify blank phone' do
      customer = Customer.create!(
        name: 'Test',
        email: 'test@example.com',
        phone: '',
        product_code: 'ABC123'
      )
      expect(customer.phone).to eq('')
    end
  end

  describe 'associations' do
    it 'has one attached email_file' do
      expect(Customer.new).to respond_to(:email_file)
    end
  end
end
