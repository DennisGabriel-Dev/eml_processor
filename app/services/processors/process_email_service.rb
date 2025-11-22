class Processors::ProcessEmailService < ApplicationService
  attr_reader :email_file_id
  attr_reader :from_email

  def initialize(email_file_id)
    @email_file_id = email_file_id
  end

  def call
    email_file = EmailFile.find(email_file_id)
    email_file.update!(status: :processing)

    @from_email = nil
    process_email(email_file)
  rescue => e
    handle_error(email_file, @from_email, e)
  end

  private

  def process_email(email_file)
    eml_content = fetch_and_validate_content(email_file)
    email_headers = parse_headers(eml_content)
    @from_email = email_headers[:from_email]
    email_body = extract_body(eml_content)

    extracted_data = Processors::EmailProcessor.call(
      email_body,
      **email_headers
    )

    customer = create_customer_if_possible(extracted_data)
    processing_log = create_success_log(email_file, extracted_data, customer, @from_email)

    email_file.update!(status: :completed)

    { success: true, customer_id: customer&.id, processing_log_id: processing_log.id }
  end

  def fetch_and_validate_content(email_file)
    raise "Arquivo .eml não encontrado" unless email_file.file.attached?

    content = email_file.file.download
    raise "Conteúdo do arquivo .eml está vazio" if content.blank?

    content.force_encoding("UTF-8")
  end

  def parse_headers(eml_content)
    {
      from_email: extract_header(eml_content, "From"),
      to_email: extract_header(eml_content, "To"),
      subject: extract_header(eml_content, "Subject")
    }
  end

  def extract_header(content, header_name)
    match = content.match(/^#{header_name}:\s*(.+)$/i)
    match ? match[1].strip : nil
  end

  def extract_body(eml_content)
    body_start = eml_content.index(/\n\n/) || eml_content.length
    eml_content[(body_start + 2)..-1] || ""
  end

  def create_customer_if_possible(extracted_data)
    return nil unless extracted_data[:email].present? || extracted_data[:phone].present?

    Customer.create!(
      name: extracted_data[:name],
      email: extracted_data[:email],
      phone: extracted_data[:phone],
      product_code: extracted_data[:product_code],
      subject: extracted_data[:subject]
    )
  end

  def create_success_log(email_file, extracted_data, customer, from_email)
    parser_used = find_parser_used(from_email)

    ProcessingLog.create!(
      email_file: email_file,
      parser_used: parser_used,
      success: true,
      extracted_data: extracted_data,
      customer: customer,
      error_message: nil
    )
  end

  def handle_error(email_file, from_email, error)
    email_file&.update_column(:status, "failed")

    parser_used = find_parser_used(from_email)

    ProcessingLog.create!(
      email_file: email_file,
      parser_used: parser_used,
      success: false,
      extracted_data: {},
      error_message: error.message
    )

    raise error
  end

  def find_parser_used(from_email)
    return "Unknown" if from_email.blank?
    EmailSource.find_by(email: from_email)&.parser_class_name || "Unknown"
  end
end
