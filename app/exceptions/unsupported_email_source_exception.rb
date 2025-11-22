class UnsupportedEmailSourceException < StandardError
  def initialize(message)
    if message.include?("@")
      super("Parceiro/Fornecedor não encontrado no banco de dados para o e-mail: #{message}. Por favor, crie uma nova implementação no modelo EmailSource.")
    else
      super(message)
    end
  end
end
