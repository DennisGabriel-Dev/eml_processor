class EmailSource < ApplicationRecord
  validates :email, presence: true, uniqueness: true
  validates :parser_class_name, presence: true
  validates :name, presence: true

  def parser_class
    parser_class_name.constantize
  rescue NameError
    raise UnsupportedEmailSourceException.new(
      "Classe de parser '#{parser_class_name}' não encontrada para o parceiro '#{name}'. Por favor, crie uma nova implementação."
    )
  end
end
