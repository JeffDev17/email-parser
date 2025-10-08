class EmailProcessor
  def self.parsers
    load_parsers! if Parsers::BaseParser.descendants.empty?
    Parsers::BaseParser.descendants.sort_by(&:name)
  end

  def self.load_parsers!
    Dir[Rails.root.join("app/services/parsers/*_parser.rb")].each do |file|
      require_dependency file
    end
  end

  def self.process(file_path)
    new(file_path).process
  end

  def initialize(file_path)
    @file_path = file_path
    @filename = File.basename(file_path)
  end

  def process
    mail = read_email
    sender = mail.from&.first
    parser_class = find_parser(mail)
    parser = parser_class.new(mail)
    extracted_data = parser.parse

    validate_contact_info!(extracted_data)

    customer = create_customer(extracted_data)
    create_log(
      sender: sender,
      status: :success,
      extracted_data: extracted_data,
      customer: customer
    )

    { success: true, customer: customer }
  rescue StandardError => e
    create_log(
      sender: mail&.from&.first || "unknown",
      status: :failure,
      error_message: e.message
    )

    { success: false, error: e.message }
  end

  private

  attr_reader :file_path, :filename

  def read_email
    email_content = File.read(@file_path, encoding: "UTF-8")
    Mail.read_from_string(email_content)
  end

  def find_parser(mail)
    self.class.parsers.find { |p| p.can_handle?(mail) } ||
      raise("No parser found for sender: #{mail.from&.first}")
  end

  def validate_contact_info!(data)
    if data[:email].blank? && data[:phone].blank?
      raise "No contact information found (email or phone required)"
    end
  end

  def create_customer(data)
    Customer.create!(
      name: data[:name],
      email: data[:email],
      phone: data[:phone],
      product_code: data[:product_code],
      subject: data[:subject]
    )
  end

  def create_log(sender:, status:, extracted_data: nil, error_message: nil, customer: nil)
    log = ProcessingLog.create!(
      filename: filename,
      sender: sender,
      status: status,
      extracted_data: extracted_data,
      error_message: error_message
    )

    attach_email_file(customer) if customer
    log
  end

  def attach_email_file(customer)
    customer.email_file.attach(
      io: File.open(@file_path),
      filename: filename,
      content_type: "message/rfc822"
    )
  end
end
