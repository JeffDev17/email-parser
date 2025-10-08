require 'rails_helper'

RSpec.describe Parsers::BaseParser do
  let(:email_content) do
    <<~EMAIL
      From: test@example.com
      To: vendas@suaempresa.com
      Subject: Test Email

      Nome: Test User
      E-mail: test@example.com
      Telefone: 11 99999-9999
    EMAIL
  end

  let(:mail) { Mail.read_from_string(email_content) }
  let(:parser) { described_class.new(mail) }

  describe '#initialize' do
    it 'stores the email object' do
      expect(parser.instance_variable_get(:@email)).to eq(mail)
    end

    it 'stores the decoded body' do
      expect(parser.instance_variable_get(:@body)).to be_a(String)
    end
  end

  describe '#parse' do
    it 'returns a hash with all required fields' do
      result = parser.parse

      expect(result).to be_a(Hash)
      expect(result).to have_key(:name)
      expect(result).to have_key(:email)
      expect(result).to have_key(:phone)
      expect(result).to have_key(:product_code)
      expect(result).to have_key(:subject)
    end

    it 'includes the email subject' do
      result = parser.parse
      expect(result[:subject]).to eq('Test Email')
    end
  end

  describe '#extract_field' do
    it 'extracts field using pattern' do
      body = "Nome: João Silva\nEmail: joao@example.com"
      pattern = /Nome:\s*(.+?)(?:\n|$)/

      result = parser.send(:extract_field, body, pattern)
      expect(result).to eq('João Silva')
    end

    it 'returns nil when pattern does not match' do
      body = "Some random text"
      pattern = /Nome:\s*(.+?)(?:\n|$)/

      result = parser.send(:extract_field, body, pattern)
      expect(result).to be_nil
    end

    it 'strips whitespace from extracted value' do
      body = "Nome:   João Silva   \n"
      pattern = /Nome:\s*(.+?)(?:\n|$)/

      result = parser.send(:extract_field, body, pattern)
      expect(result).to eq('João Silva')
    end
  end
end
