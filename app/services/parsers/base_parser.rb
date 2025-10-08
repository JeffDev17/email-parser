module Parsers
  class BaseParser
    def self.can_handle?(email)
    end

    def initialize(email)
      @email = email
      @body = email.body.decoded
    end

    def parse
      {
        name: extract_name,
        email: extract_email,
        phone: extract_phone,
        product_code: extract_product_code,
        subject: @email.subject
      }
    end

    private

    attr_reader :email, :body

    def extract_name
    end

    def extract_email
    end

    def extract_phone
    end

    def extract_product_code
    end

    def extract_field(text, pattern)
      match = text.match(pattern)
      match[1].strip if match
    end
  end
end
