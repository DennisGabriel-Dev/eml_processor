# Makefile para EML Processor
# Facilita comandos comuns do projeto

COMPOSE = docker compose
APP_CONTAINER = rails_app
WEB_SERVICE = web

.PHONY: help build up down restart logs console test seed setup clean lint rails
.PHONY: db db-create db-migrate db-rollback db-reset db-seed db-console
.PHONY: test-watch bundle lint-fix clean-all logs-sidekiq logs-all
.PHONY: ps status info sidekiq shell shell-db shell-redis dev stop

# Comando padrão: mostra ajuda
.DEFAULT_GOAL := help

help: ## Mostra esta mensagem de ajuda
	@echo "Comandos disponíveis:"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

# Docker Compose
build: ## Constrói os containers Docker
	@echo "🔨 Construindo containers..."
	$(COMPOSE) build

up: ## Inicia os serviços em background
	@echo "🚀 Iniciando serviços..."
	$(COMPOSE) up -d
	@echo "✅ Serviços iniciados! Acesse http://localhost:3000"

down: ## Para os serviços
	@echo "🛑 Parando serviços..."
	$(COMPOSE) down

restart: ## Reinicia os serviços
	@echo "🔄 Reiniciando serviços..."
	$(COMPOSE) restart

logs: ## Mostra logs do serviço web
	$(COMPOSE) logs -f $(WEB_SERVICE)

logs-sidekiq: ## Mostra logs do Sidekiq
	$(COMPOSE) logs -f sidekiq

logs-all: ## Mostra logs de todos os serviços
	$(COMPOSE) logs -f

# Setup e Configuração
setup: ## Configura o projeto (cria banco, executa migrations e seeds)
	@echo "⚙️  Configurando projeto..."
	$(COMPOSE) exec $(WEB_SERVICE) bin/rails db:create db:migrate db:seed
	@echo "✅ Projeto configurado!"

# Banco de Dados
db: ## Acessa console do PostgreSQL
	$(COMPOSE) exec db psql -U postgres -d postgres

db-create: ## Cria o banco de dados
	$(COMPOSE) exec $(WEB_SERVICE) bin/rails db:create

db-migrate: ## Executa migrations pendentes
	$(COMPOSE) exec $(WEB_SERVICE) bin/rails db:migrate

db-rollback: ## Reverte a última migration
	$(COMPOSE) exec $(WEB_SERVICE) bin/rails db:rollback

db-reset: ## Reseta o banco de dados (CUIDADO: apaga todos os dados)
	@echo "⚠️  ATENÇÃO: Isso vai apagar todos os dados!"
	@read -p "Tem certeza? (s/N): " confirm && [ "$$confirm" = "s" ] || exit 1
	$(COMPOSE) exec $(WEB_SERVICE) bin/rails db:reset

db-seed: ## Executa seeds
	@echo "🌱 Executando seeds..."
	$(COMPOSE) exec $(WEB_SERVICE) bin/rails db:seed
	@echo "✅ Seeds executados!"

db-console: ## Acessa console Rails (irb)
	$(COMPOSE) exec $(WEB_SERVICE) bin/rails console

# Testes
test: ## Executa todos os testes
	@echo "🧪 Executando testes..."
	$(COMPOSE) exec $(WEB_SERVICE) bundle exec rspec

test-watch: ## Executa testes em modo watch (requer guard ou similar)
	$(COMPOSE) exec $(WEB_SERVICE) bundle exec guard

# Desenvolvimento
console: ## Acessa console Rails
	$(COMPOSE) exec $(WEB_SERVICE) bin/rails console

rails: ## Executa comando Rails (use: make rails CMD="db:migrate")
	@if [ -z "$(CMD)" ]; then \
		echo "❌ Erro: Use 'make rails CMD=\"comando\"'"; \
		exit 1; \
	fi
	$(COMPOSE) exec $(WEB_SERVICE) bin/rails $(CMD)

bundle: ## Instala dependências do Gemfile
	@echo "📦 Instalando dependências..."
	$(COMPOSE) exec $(WEB_SERVICE) bundle install

# Linting e Qualidade
lint: ## Executa Rubocop
	@echo "🔍 Executando Rubocop..."
	$(COMPOSE) exec $(WEB_SERVICE) bundle exec rubocop

lint-fix: ## Executa Rubocop com auto-correção
	@echo "🔧 Corrigindo problemas do Rubocop..."
	$(COMPOSE) exec $(WEB_SERVICE) bundle exec rubocop -a

# Limpeza
clean: ## Limpa cache e arquivos temporários
	@echo "🧹 Limpando cache..."
	$(COMPOSE) exec $(WEB_SERVICE) bin/rails tmp:clear
	@echo "✅ Cache limpo!"

clean-all: ## Limpa tudo (cache, logs, tmp)
	@echo "🧹 Limpando tudo..."
	$(COMPOSE) exec $(WEB_SERVICE) bin/rails tmp:clear log:clear
	@echo "✅ Limpeza completa!"

# Status
ps: ## Mostra status dos containers
	$(COMPOSE) ps

status: ## Mostra status detalhado dos serviços
	@echo "📊 Status dos serviços:"
	@echo ""
	@echo "Containers:"
	@$(COMPOSE) ps
	@echo ""
	@echo "Uso de recursos:"
	@docker stats --no-stream --format "table {{.Container}}\t{{.CPUPerc}}\t{{.MemUsage}}" $$($(COMPOSE) ps -q)

# Sidekiq
sidekiq: ## Acessa interface web do Sidekiq (abre no navegador)
	@echo "🔗 Acesse: http://localhost:3000/sidekiq"

# Utilitários
shell: ## Abre shell dentro do container web
	$(COMPOSE) exec $(WEB_SERVICE) /bin/bash

shell-db: ## Abre shell dentro do container do banco
	$(COMPOSE) exec db /bin/bash

shell-redis: ## Abre shell dentro do container Redis
	$(COMPOSE) exec redis /bin/bash

# Desenvolvimento rápido
dev: ## Inicia ambiente de desenvolvimento completo
	@echo "🚀 Iniciando ambiente de desenvolvimento..."
	@make build
	@make up
	@sleep 5
	@make setup
	@echo ""
	@echo "✅ Ambiente pronto!"
	@echo "📱 Acesse: http://localhost:3000"
	@echo "📊 Sidekiq: http://localhost:3000/sidekiq"

stop: ## Para todos os serviços
	@make down

# Informações
info: ## Mostra informações do projeto
	@echo "📋 Informações do Projeto:"
	@echo ""
	@echo "Serviços disponíveis:"
	@echo "  - Web: http://localhost:3000"
	@echo "  - Sidekiq: http://localhost:3000/sidekiq"
	@echo ""
	@echo "Containers:"
	@$(COMPOSE) ps
	@echo ""
	@echo "Para mais informações, execute: make help"
