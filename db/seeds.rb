# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

# Seeds para EmailSources (Parceiros/Fornecedores)
EmailSource.find_or_create_by!(email: "loja@fornecedorA.com") do |source|
  source.name = "Fornecedor A"
  source.parser_class_name = "Parsers::FornecedorAParser"
end

EmailSource.find_or_create_by!(email: "contato@parceiroB.com") do |source|
  source.name = "Parceiro B"
  source.parser_class_name = "Parsers::ParceiroBParser"
end
