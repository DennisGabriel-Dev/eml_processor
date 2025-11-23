class UnsupportedEmailSourceException < StandardError
  def initialize(message)
    if message.include?("@")
      super("EmailSource não encontrado no banco de dados para o e-mail: #{message}. Por favor, crie uma nova implementação de parser para o email: #{message}.")
    else
      super(message)
    end
  end
end
