COMPOSE = docker compose
APP_CONTAINER = rails_app

.PHONY: test

test:
	@echo "Running tests..."
	$(COMPOSE) exec web rspec

seed:
	@echo "Seeding database..."
	$(COMPOSE) exec web bin/rails db:seed