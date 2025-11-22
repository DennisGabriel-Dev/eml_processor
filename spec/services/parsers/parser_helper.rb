require "spec_helper"
require_relative "../../../app/services/parsers/base_parser"
require_relative "../../../app/services/parsers/fornecedor_a_parser"
require_relative "../../../app/services/parsers/parceiro_b_parser"

# Helper para ler arquivos de email
def read_email_file(filename)
  File.read(File.join(__dir__, "../../../emails", filename))
end

def parse_email_file(email_content)
  from_match = email_content.match(/^From:\s*(.+)$/)
  to_match = email_content.match(/^To:\s*(.+)$/)
  subject_match = email_content.match(/^Subject:\s*(.+)$/)

  from_email = from_match ? from_match[1].strip : ""
  to_email = to_match ? to_match[1].strip : ""
  subject = subject_match ? subject_match[1].strip : ""

  body_start = email_content.index(/\n\n/) || email_content.length
  body = email_content[(body_start + 2)..-1] || ""

  {
    from_email: from_email,
    to_email: to_email,
    subject: subject,
    body: body
  }
end
