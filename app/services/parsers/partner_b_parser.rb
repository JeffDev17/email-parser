module Parsers
  class PartnerBParser < BaseParser
    DOMAIN = "parceiroB.com"

    def self.can_handle?(email)
      email.from&.first&.include?(DOMAIN)
    end

    private

    def extract_name
      extract_field(body, /^(?:Nome completo|Nome do cliente|Cliente|Nome):\s*(.+?)(?:\r?\n|$)/im)
    end

    def extract_email
      extract_field(body, /^(?:Email|E-mail de contato):\s*(.+?)(?:\r?\n|$)/im)
    end

    def extract_phone
      extract_field(body, /^Telefone:\s*(.+?)(?:\r?\n|$)/im)
    end

    def extract_product_code
      match = body.match(/^(?:Produto|Código do produto|Produto de interesse):\s*(PROD-\d+)/im)
      match&.[](1)
    end
  end
end
