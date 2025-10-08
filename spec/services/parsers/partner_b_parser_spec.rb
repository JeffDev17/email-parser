require 'rails_helper'

RSpec.describe Parsers::PartnerBParser do
  describe '.can_handle?' do
    it 'returns true for emails from parceiroB.com' do
      email = Mail.new do
        from 'contato@parceiroB.com'
        to 'vendas@suaempresa.com'
      end

      expect(described_class.can_handle?(email)).to be true
    end

    it 'returns false for emails from other domains' do
      email = Mail.new do
        from 'loja@fornecedorA.com'
        to 'vendas@suaempresa.com'
      end

      expect(described_class.can_handle?(email)).to be false
    end
  end

  describe '#parse' do
    context 'with complete email (email4.eml)' do
      let(:email_content) { File.read(Rails.root.join('emails/email4.eml'), encoding: 'UTF-8') }
      let(:mail) { Mail.read_from_string(email_content) }
      let(:parser) { described_class.new(mail) }

      it 'extracts all information correctly' do
        result = parser.parse

        expect(result[:name]).to eq('Ana Costa')
        expect(result[:email]).to eq('ana.costa@example.com')
        expect(result[:phone]).to eq('+55 31 97777-1111')
        expect(result[:product_code]).to eq('PROD-555')
        expect(result[:subject]).to eq('Cliente interessado no PROD-555')
      end
    end

    context 'with complete email (email5.eml)' do
      let(:email_content) { File.read(Rails.root.join('emails/email5.eml'), encoding: 'UTF-8') }
      let(:mail) { Mail.read_from_string(email_content) }
      let(:parser) { described_class.new(mail) }

      it 'extracts name without label prefix' do
        result = parser.parse

        expect(result[:name]).to eq('Ricardo Almeida')
        expect(result[:name]).not_to include('Nome completo:')
      end

      it 'extracts all information correctly' do
        result = parser.parse

        expect(result[:email]).to eq('ricardo.almeida@example.com')
        expect(result[:phone]).to eq('41 98888-2222')
        expect(result[:product_code]).to eq('PROD-888')
        expect(result[:subject]).to eq('Solicitação recebida - PROD-888')
      end
    end

    context 'with email without email field (email6.eml)' do
      let(:email_content) { File.read(Rails.root.join('emails/email6.eml'), encoding: 'UTF-8') }
      let(:mail) { Mail.read_from_string(email_content) }
      let(:parser) { described_class.new(mail) }

      it 'extracts name, phone, and product code' do
        result = parser.parse

        expect(result[:name]).to eq('Fernanda Lima')
        expect(result[:email]).to be_nil
        expect(result[:phone]).to eq('61 93333-4444')
        expect(result[:product_code]).to eq('PROD-999')
      end
    end

    context 'with different name labels' do
      it 'extracts from "Nome completo:"' do
        email_content = <<~EMAIL
          From: contato@parceiroB.com
          To: vendas@suaempresa.com
          Subject: Test

          Nome completo: João Silva
          E-mail: joao@example.com
          Código do produto: PROD-123
        EMAIL
        mail = Mail.read_from_string(email_content)
        parser = described_class.new(mail)

        result = parser.parse
        expect(result[:name]).to eq('João Silva')
      end

      it 'extracts from "Nome do cliente:"' do
        email_content = <<~EMAIL
          From: contato@parceiroB.com
          To: vendas@suaempresa.com
          Subject: Test

          Nome do cliente: Maria Santos
          E-mail: maria@example.com
          Produto: PROD-456
        EMAIL
        mail = Mail.read_from_string(email_content)
        parser = described_class.new(mail)

        result = parser.parse
        expect(result[:name]).to eq('Maria Santos')
      end

      it 'extracts from "Cliente:"' do
        email_content = <<~EMAIL
          From: contato@parceiroB.com
          To: vendas@suaempresa.com
          Subject: Test

          Cliente: Pedro Costa
          Telefone: 11 99999-9999
          Código do produto: PROD-789
        EMAIL
        mail = Mail.read_from_string(email_content)
        parser = described_class.new(mail)

        result = parser.parse
        expect(result[:name]).to eq('Pedro Costa')
      end
    end

    context 'with PROD-XXX format variations' do
      it 'extracts product code from "Produto:"' do
        email_content = <<~EMAIL
          From: contato@parceiroB.com
          To: vendas@suaempresa.com
          Subject: Test

          Nome: Test User
          E-mail: test@example.com
          Produto: PROD-111
        EMAIL
        mail = Mail.read_from_string(email_content)
        parser = described_class.new(mail)

        result = parser.parse
        expect(result[:product_code]).to eq('PROD-111')
      end

      it 'extracts product code from "Código do produto:"' do
        email_content = <<~EMAIL
          From: contato@parceiroB.com
          To: vendas@suaempresa.com
          Subject: Test

          Nome: Test User
          Telefone: 11 99999-9999
          Código do produto: PROD-222
        EMAIL
        mail = Mail.read_from_string(email_content)
        parser = described_class.new(mail)

        result = parser.parse
        expect(result[:product_code]).to eq('PROD-222')
      end
    end
  end
end
