require 'rails_helper'

RSpec.describe Parsers::SupplierAParser do
  describe '.can_handle?' do
    it 'returns true for emails from fornecedorA.com' do
      email = Mail.new do
        from 'loja@fornecedorA.com'
        to 'vendas@suaempresa.com'
      end

      expect(described_class.can_handle?(email)).to be true
    end

    it 'returns false for emails from other domains' do
      email = Mail.new do
        from 'contato@parceiroB.com'
        to 'vendas@suaempresa.com'
      end

      expect(described_class.can_handle?(email)).to be false
    end
  end

  describe '#parse' do
    context 'with complete email (email1.eml)' do
      let(:email_content) { File.read(Rails.root.join('emails/email1.eml'), encoding: 'UTF-8') }
      let(:mail) { Mail.read_from_string(email_content) }
      let(:parser) { described_class.new(mail) }

      it 'extracts all information correctly' do
        result = parser.parse

        expect(result[:name]).to eq('João da Silva')
        expect(result[:email]).to eq('joao.silva@example.com')
        expect(result[:phone]).to eq('(11) 91234-5678')
        expect(result[:product_code]).to eq('ABC123')
        expect(result[:subject]).to eq('Pedido de orçamento - Produto ABC123')
      end
    end

    context 'with complete email (email2.eml)' do
      let(:email_content) { File.read(Rails.root.join('emails/email2.eml'), encoding: 'UTF-8') }
      let(:mail) { Mail.read_from_string(email_content) }
      let(:parser) { described_class.new(mail) }

      it 'extracts all information correctly' do
        result = parser.parse

        expect(result[:name]).to eq('Maria Oliveira')
        expect(result[:email]).to eq('maria.oliveira@example.com')
        expect(result[:phone]).to eq('21 99876-5432')
        expect(result[:product_code]).to eq('XYZ987')
        expect(result[:subject]).to eq('Interesse no produto XYZ987')
      end
    end

    context 'with email without phone (email3.eml)' do
      let(:email_content) { File.read(Rails.root.join('emails/email3.eml'), encoding: 'UTF-8') }
      let(:mail) { Mail.read_from_string(email_content) }
      let(:parser) { described_class.new(mail) }

      it 'extracts name, email, and product code' do
        result = parser.parse

        expect(result[:name]).to eq('Pedro Santos')
        expect(result[:email]).to eq('pedro.santos@example.com')
        expect(result[:phone]).to be_nil
        expect(result[:product_code]).to eq('LMN456')
      end
    end

    context 'with product code in subject' do
      let(:email_content) do
        <<~EMAIL
          From: loja@fornecedorA.com
          To: vendas@suaempresa.com
          Subject: Interesse no produto ABC999

          Olá!

          Nome: Carlos Silva
          E-mail: carlos@example.com

          Gostaria de mais informações.
        EMAIL
      end
      let(:mail) { Mail.read_from_string(email_content) }
      let(:parser) { described_class.new(mail) }

      it 'extracts product code from subject' do
        result = parser.parse

        expect(result[:product_code]).to eq('ABC999')
      end
    end

    context 'with product code in body' do
      let(:email_content) do
        <<~EMAIL
          From: loja@fornecedorA.com
          To: vendas@suaempresa.com
          Subject: Pedido de informação

          Nome: Ana Costa
          E-mail: ana@example.com

          Código: XYZ123
        EMAIL
      end
      let(:mail) { Mail.read_from_string(email_content) }
      let(:parser) { described_class.new(mail) }

      it 'extracts product code from body' do
        result = parser.parse

        expect(result[:product_code]).to eq('XYZ123')
      end
    end
  end
end
