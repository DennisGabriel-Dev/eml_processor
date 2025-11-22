class Processors::EmailProcessor < ApplicationService
  def initialize(email_content, from_email:, to_email:, subject:)
    @email_content = email_content
    @from_email = from_email
    @to_email = to_email
    @subject = subject
  end

  def call
    email_source = EmailSource.find_by(email: @from_email)
    raise UnsupportedEmailSourceException.new(@from_email) unless email_source

    parser_class = email_source.parser_class
    parser = parser_class.new(@email_content, from_email: @from_email, to_email: @to_email, subject: @subject)

    parser.call
  end
end
