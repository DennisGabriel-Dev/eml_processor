class ProcessEmailJob < ApplicationJob
  queue_as :default

  def perform(email_file_id)
    email_file = nil
    from_email = nil
    extracted_data = nil

    begin
      email_file = EmailFile.find(email_file_id)
      email_file.update!(status: :processing)

      raise StandardError.new("Arquivo .eml não encontrado") unless email_file.file.attached?

      eml_content = email_file.file.download
      raise StandardError.new("Conteúdo do arquivo .eml está vazio") if eml_content.nil? || eml_content.empty?

      # Force encoding to UTF-8 to avoid regex issues
      eml_content = eml_content.force_encoding("UTF-8")

      # Extract headers from email file
      from_email = extract_header(eml_content, "From")
      to_email = extract_header(eml_content, "To")
      subject = extract_header(eml_content, "Subject")

      # Extract body from email (everything after the first blank line after headers)
      body_start = eml_content.index(/\n\n/) || eml_content.length
      email_body = eml_content[(body_start + 2)..-1] || ""

      # Process email using EmailProcessor
      extracted_data = Processors::EmailProcessor.call(
        email_body,
        from_email: from_email,
        to_email: to_email,
        subject: subject
      )

      Rails.logger.debug("Extracted data: #{extracted_data.inspect}")

      # Busca o EmailSource para obter o parser usado
      email_source = EmailSource.find_by(email: from_email)
      parser_used = email_source&.parser_class_name || "Unknown"

      # Cria ProcessingLog com sucesso
      processing_log = ProcessingLog.create!(
        email_file: email_file,
        parser_used: parser_used,
        success: true,
        extracted_data: extracted_data,
        error_message: nil
      )

      # Verifica se tem email ou telefone para criar Customer
      customer = nil
      Rails.logger.debug("Checking customer creation - email: #{extracted_data[:email].inspect}, phone: #{extracted_data[:phone].inspect}")

      if extracted_data[:email].present? || extracted_data[:phone].present?
        customer = Customer.create!(
          name: extracted_data[:name],
          email: extracted_data[:email],
          phone: extracted_data[:phone],
          product_code: extracted_data[:product_code],
          subject: extracted_data[:subject]
        )
        Rails.logger.debug("Customer created: #{customer.inspect}")

        # Atualiza ProcessingLog com customer_id
        processing_log.update!(customer: customer)
      else
        # Log para debug: por que não criou customer?
        Rails.logger.warn("Customer não criado - extracted_data: #{extracted_data.inspect}")
      end

      # Atualiza status do EmailFile para completed
      email_file.update!(status: :completed)

      { success: true, customer_id: customer&.id, processing_log_id: processing_log.id }
    rescue StandardError => e
      # Em caso de erro, atualiza status para failed e cria log de erro
      if email_file_id
        email_file = EmailFile.find_by(id: email_file_id)
        email_file&.update_column(:status, "failed")
      end

      # Busca o EmailSource para obter o parser usado (mesmo em caso de erro)
      email_source = EmailSource.find_by(email: from_email) if from_email.present?
      parser_used = email_source&.parser_class_name || "Unknown"

      # Cria ProcessingLog com erro
      ProcessingLog.create!(
        email_file: email_file,
        parser_used: parser_used,
        success: false,
        extracted_data: extracted_data || {},
        error_message: e.message
      )

      # Re-raise para que o Sidekiq possa fazer retry se configurado
      raise e
    end
  end

  private

  def extract_header(content, header_name)
    return nil if content.nil?

    match = content.match(/^#{header_name}:\s*(.+)$/i)
    match ? match[1].strip : nil
  end
end
