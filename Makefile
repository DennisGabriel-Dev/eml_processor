COMPOSE = docker compose
APP_CONTAINER = rails_app

.PHONY: test

test:
	@echo "Running tests..."
	$(COMPOSE) exec web rspec