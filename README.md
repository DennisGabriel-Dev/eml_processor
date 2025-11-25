# EML Processor

Sistema de processamento de arquivos `.eml` que extrai informações de clientes de emails recebidos de diferentes fornecedores/parceiros, utilizando parsers específicos para cada origem.

## 📋 Índice

- [Características](#-características)
- [Tecnologias](#-tecnologias)
- [Pré-requisitos](#-pré-requisitos)
- [Instalação](#-instalação)
- [Configuração](#-configuração)
- [Uso](#-uso)
- [Estrutura do Projeto](#-estrutura-do-projeto)
- [Testes](#-testes)
- [Jobs em Background](#-jobs-em-background)
- [Comandos Úteis](#-comandos-úteis)

## ✨ Características

- **Upload de arquivos .eml**: Upload individual ou em lote
- **Processamento em background**: Jobs assíncronos com Sidekiq + Redis
- **Parsers dinâmicos**: Sistema extensível de parsers baseado em Strategy Pattern
- **Múltiplos fornecedores**: Suporte a diferentes formatos de email por fornecedor
- **Rastreabilidade**: Logs detalhados de cada processamento
- **Interface web**: Interface Bootstrap para gerenciamento
- **Busca avançada**: Filtros e busca com Ransack
- **Limpeza automática**: Job periódico para limpeza de logs antigos

## 🛠 Tecnologias

- **Ruby on Rails 8.1**
- **PostgreSQL 17**
- **Redis 8**
- **Sidekiq** (processamento de jobs em background)
- **Active Storage** (armazenamento de arquivos)
- **RSpec** (testes)
- **Bootstrap 5** (interface)
- **Docker & Docker Compose**

## 📦 Pré-requisitos

- Docker e Docker Compose instalados
- Git

## 🚀 Instalação

### 1. Clone o repositório

```bash
git clone https://github.com/DennisGabriel-Dev/eml_processor.git
cd eml_processor
```

### 2. Construa os containers

```bash
make build
# ou
docker compose build
```

### 3. Inicie os serviços

```bash
make up
# ou
docker compose up -d
```

### 4. Configure o banco de dados

```bash
make setup
# ou
docker compose exec web bin/rails db:create db:migrate db:seed
```

## ⚙️ Configuração

### Seeds

O projeto inclui seeds básicos que criam os seguintes `EmailSource`:

- **Fornecedor A** (`loja@fornecedorA.com`) → `Parsers::FornecedorAParser`
- **Parceiro B** (`contato@parceiroB.com`) → `Parsers::ParceiroBParser`

Para executar os seeds:

```bash
make seed
# ou
docker compose exec web bin/rails db:seed
```

## 📖 Uso

### Acessando a aplicação

Após iniciar os containers, acesse:

- **Aplicação web**: http://localhost:3000
- **Sidekiq Web UI**: http://localhost:3000/sidekiq (se configurado)

### Upload de arquivos .eml

1. **Upload individual**:
   - Acesse `/email_files/new`
   - Selecione um arquivo `.eml`
   - O sistema extrai automaticamente os headers (From, To, Subject)
   - Clique em "Enviar e Processar"

2. **Upload em lote**:
   - Acesse `/email_files/batch_new`
   - Selecione múltiplos arquivos `.eml`
   - O sistema processa todos em paralelo

### Gerenciamento de Email Sources

Para adicionar novos fornecedores/parceiros:

1. Acesse `/email_sources`
2. Clique em "Novo Email Source"
3. Preencha:
   - **Email**: Email do remetente (ex: `loja@fornecedorA.com`)
   - **Nome**: Nome amigável do fornecedor
   - **Parser Class**: Classe do parser (ex: `Parsers::FornecedorAParser`)
4. Salve

### Visualização de dados

- **Email Files**: `/email_files` - Lista de arquivos processados
- **Customers**: `/customers` - Clientes extraídos dos emails
- **Processing Logs**: `/processing_logs` - Logs detalhados de processamento
- **Email Sources**: `/email_sources` - Fornecedores/parceiros cadastrados

## 📁 Estrutura do Projeto

```
eml_processor/
├── app/
│   ├── controllers/        # Controllers Rails
│   ├── models/             # Models (Customer, EmailFile, ProcessingLog, EmailSource)
│   ├── services/
│   │   ├── parsers/        # Parsers específicos por fornecedor
│   │   └── processors/     # Processadores de email
│   ├── jobs/               # Background jobs (Sidekiq)
│   └── views/              # Views ERB
├── config/
│   ├── initializers/
│   │   ├── sidekiq.rb      # Configuração do Sidekiq
│   │   └── sidekiq_cron.rb # Jobs periódicos
│   └── routes.rb            # Rotas da aplicação
├── db/
│   ├── migrate/            # Migrations
│   └── seeds.rb            # Seeds
├── spec/                   # Testes RSpec
└── docker-compose.yml       # Configuração Docker
```

### Models Principais

- **EmailFile**: Representa um arquivo .eml enviado
  - Status: `pending`, `processing`, `completed`, `failed`
  - Armazena arquivo via Active Storage

- **Customer**: Cliente extraído do email
  - Requer: `name`, `product_code`
  - Opcional: `email` ou `phone` (pelo menos um deve estar presente)

- **ProcessingLog**: Log de cada processamento
  - Armazena dados extraídos (JSON)
  - Registra sucesso/falha
  - Relacionado a `EmailFile` e `Customer`

- **EmailSource**: Fornecedor/parceiro cadastrado
  - Define qual parser usar baseado no email do remetente

## 🧪 Testes

### Executar todos os testes

```bash
make test
# ou
docker compose exec web bundle exec rspec
```

### Executar testes específicos

```bash
# Testes de um arquivo
docker compose exec web bundle exec rspec spec/models/customer_spec.rb

# Testes de um diretório
docker compose exec web bundle exec rspec spec/services/parsers/

# Teste específico
docker compose exec web bundle exec rspec spec/jobs/process_email_job_spec.rb:53
```

### Cobertura de Testes

O projeto inclui testes para:

- ✅ Models (Customer, EmailFile, ProcessingLog)
- ✅ Parsers (FornecedorAParser, ParceiroBParser)
- ✅ Jobs (ProcessEmailJob, CleanupProcessingLogsJob)
- ✅ Services (EmailProcessor, ProcessEmailService)

## 🔄 Jobs em Background

### ProcessEmailJob

Processa arquivos `.eml` em background:

- Lê o arquivo do Active Storage
- Extrai headers e corpo do email
- Identifica o parser baseado no remetente
- Extrai dados do cliente
- Cria `Customer` e `ProcessingLog`
- Atualiza status do `EmailFile`

### CleanupProcessingLogsJob

Job periódico que limpa logs antigos:

- Executa diariamente às 00:00 (configurável)
- Remove logs mais antigos que 30 dias (padrão)
- Configurado via `sidekiq-cron` em `config/initializers/sidekiq_cron.rb`

## 🛠 Comandos Úteis

### Docker Compose

```bash
# Iniciar serviços
make up
docker compose up -d

# Parar serviços
make down
docker compose down

# Ver logs
make logs
docker compose logs -f web

# Logs do Sidekiq
docker compose logs -f sidekiq

# Acessar console Rails
make console
docker compose exec web bin/rails console

# Executar comandos Rails
make rails CMD="db:migrate"
docker compose exec web bin/rails db:migrate
```

### Banco de Dados

```bash
# Criar banco
make db:create
docker compose exec web bin/rails db:create

# Executar migrations
make db:migrate
docker compose exec web bin/rails db:migrate

# Rollback
make db:rollback
docker compose exec web bin/rails db:rollback

# Resetar banco (CUIDADO: apaga todos os dados)
make db:reset
docker compose exec web bin/rails db:reset

# Seeds
make seed
docker compose exec web bin/rails db:seed
```

### Desenvolvimento

```bash
# Instalar dependências
make bundle
docker compose exec web bundle install

# Verificar sintaxe (Rubocop)
make lint
docker compose exec web bundle exec rubocop

# Limpar cache
make clean
docker compose exec web bin/rails tmp:clear
```

## 📝 Criando um Novo Parser

Para adicionar suporte a um novo fornecedor:

1. **Crie o parser** em `app/services/parsers/`:

```ruby
module Parsers
  class NovoFornecedorParser < BaseParser
    private

    def extract_name
      # Sua lógica de extração
    end

    def extract_email
      # Sua lógica de extração
    end

    def extract_phone
      # Sua lógica de extração
    end

    def extract_product_code
      # Sua lógica de extração
    end
  end
end
```

2. **Cadastre o EmailSource** via interface web ou console:

```ruby
EmailSource.create!(
  email: "contato@novofornecedor.com",
  name: "Novo Fornecedor",
  parser_class_name: "Parsers::NovoFornecedorParser"
)
```

3. **Teste** com emails reais do novo fornecedor

## 🐛 Troubleshooting

### Erro: "Cannot connect to database"

Verifique se o container do PostgreSQL está rodando:

```bash
docker compose ps
docker compose up db
```

### Erro: "Redis connection failed"

Verifique se o container do Redis está rodando:

```bash
docker compose ps
docker compose up redis
```

### Jobs não estão sendo processados

Verifique se o Sidekiq está rodando:

```bash
docker compose ps sidekiq
docker compose logs sidekiq
```

### Arquivo .eml não encontrado

Certifique-se de que o arquivo foi anexado corretamente via Active Storage. Verifique os logs:

```bash
docker compose logs web
```


