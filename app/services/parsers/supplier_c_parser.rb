module Parsers
  class SupplierCParser < BaseParser
    DOMAIN = "fornecedorC.com"

    def self.can_handle?(email)
      email.from&.first&.include?(DOMAIN)
    end

    private

    def extract_name
      extract_field(body, /^(?:Nome|Cliente):\s*(.+?)(?:\r?\n|$)/im)
    end

    def extract_email
      extract_field(body, /^(?:Email|Contato):\s*(.+?)(?:\r?\n|$)/im)
    end

    def extract_phone
      extract_field(body, /^(?:Tel|Telefone|Celular):\s*(.+?)(?:\r?\n|$)/im)
    end

    def extract_product_code
      match = body.match(/^(?:SKU|Código|Produto):\s*([A-Z0-9-]+)/im)
      match&.[](1)
    end
  end
end
