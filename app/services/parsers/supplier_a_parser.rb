module Parsers
  class SupplierAParser < BaseParser
    DOMAIN = "fornecedorA.com"

    def self.can_handle?(email)
      email.from&.first&.include?(DOMAIN)
    end

    private

    def extract_name
      extract_field(body, /^(?:Nome completo|Nome do cliente|Cliente|Nome):\s*(.+?)(?:\r?\n|$)/im)
    end

    def extract_email
      extract_field(body, /^E-mail:\s*(.+?)(?:\r?\n|$)/im)
    end

    def extract_phone
      extract_field(body, /^Telefone:\s*(.+?)(?:\r?\n|$)/im)
    end

    def extract_product_code
      subject_match = email.subject&.match(/([A-Z]{3}\d{3})/i)
      return subject_match[1] if subject_match

      body_match = body.match(/código[:\s]*([A-Z]{3}\d{3})/i)
      body_match&.[](1)
    end
  end
end
