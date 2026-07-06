.PHONY: generate generate-check backend-run backend-check backend-test ingest-all ingest-defaults mobile-generate mobile-check mobile-test docker-build docker-run

BACKEND_IMAGE ?= challenge-backend:local
BACKEND_PORT ?= 8000
DATABASE_PATH ?= /tmp/backend.sqlite3
API_URL ?= http://localhost:$(BACKEND_PORT)
ADMIN_TOKEN ?= admin-token
DATA_DIR ?= data/default

generate:
	server-app/.venv/bin/python api-contract/tools/generate.py

generate-check:
	server-app/.venv/bin/python api-contract/tools/generate.py --check

backend-run:
	cd server-app && .venv/bin/fastapi run app/main.py --host 0.0.0.0 --port $(BACKEND_PORT)

backend-check:
	cd server-app && .venv/bin/python -m compileall app

backend-test:
	cd server-app && .venv/bin/python -m pytest

ingest-defaults: ingest-all

ingest-all:
	curl --fail-with-body -sS -X POST "$(API_URL)/v1/admin/ingestions/csv" \
		-H "Authorization: Bearer $(ADMIN_TOKEN)" \
		-F "items=@$(DATA_DIR)/items.csv" \
		-F "orderable_items=@$(DATA_DIR)/orderable_items.csv" \
		-F "inventory=@$(DATA_DIR)/inventory.csv" \
		-F "order_recommendations=@$(DATA_DIR)/order_recommendations.csv"

mobile-generate:
	cd mobile-app && dart run build_runner build

mobile-check:
	cd mobile-app && flutter analyze

mobile-test:
	cd mobile-app && flutter test

docker-build:
	docker build -t $(BACKEND_IMAGE) server-app

docker-run:
	docker run --rm -p $(BACKEND_PORT):8000 -e DATABASE_PATH=$(DATABASE_PATH) $(BACKEND_IMAGE)
