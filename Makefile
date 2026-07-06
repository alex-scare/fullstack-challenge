.PHONY: generate generate-check backend-run backend-check backend-test ingest-all ingest-defaults mobile-generate mobile-check mobile-test docker-build docker-run

BACKEND_IMAGE ?= challenge-backend:local
BACKEND_PORT ?= 8000
DATABASE_PATH ?= /tmp/backend.sqlite3
API_URL ?= http://localhost:$(BACKEND_PORT)
ADMIN_TOKEN ?= admin-token
DATA_DIR ?= data/default
OPENAPI_GENERATOR_VERSION ?= 7.23.0
OPENAPI_GENERATOR_JAR ?= .openapi-generator/openapi-generator-cli-$(OPENAPI_GENERATOR_VERSION).jar
MOBILE_API_NAMES ?= Health:Stores:Recommendations
MOBILE_MODEL_NAMES ?= HealthResponse:ErrorResponse:StoreListResponse:Store:CategoryListResponse:CategoryOption:RecommendationPage:RecommendationRow

$(OPENAPI_GENERATOR_JAR):
	mkdir -p $(dir $@)
	curl -fsSL "https://repo1.maven.org/maven2/org/openapitools/openapi-generator-cli/$(OPENAPI_GENERATOR_VERSION)/openapi-generator-cli-$(OPENAPI_GENERATOR_VERSION).jar" -o "$@"

generate: $(OPENAPI_GENERATOR_JAR)
	server-app/.venv/bin/datamodel-codegen \
		--input api-contract/openapi.yaml \
		--input-file-type openapi \
		--openapi-scopes schemas \
		--output server-app/app/generated/models.py \
		--output-model-type pydantic_v2.BaseModel \
		--target-python-version 3.12 \
		--target-pydantic-version 2.12 \
		--enum-field-as-literal all \
		--extra-fields forbid \
		--formatters builtin \
		--disable-timestamp
	rm -rf mobile-app/packages/challenge_api/lib/api mobile-app/packages/challenge_api/lib/model
	java -jar $(OPENAPI_GENERATOR_JAR) generate \
		-g dart \
		-i api-contract/openapi.yaml \
		-o mobile-app/packages/challenge_api \
		--additional-properties=pubName=challenge_api,pubLibrary=challenge_api,pubDescription=GeneratedChallengeApiClient,pubVersion=0.1.0,pubPublishTo=none,serializationLibrary=native_serialization \
		--global-property apis=$(MOBILE_API_NAMES),models=$(MOBILE_MODEL_NAMES),supportingFiles,apiDocs=false,modelDocs=false,apiTests=false,modelTests=false \
		--minimal-update >/dev/null
	sed -i.bak "/^homepage: /d" mobile-app/packages/challenge_api/pubspec.yaml
	rm -rf \
		mobile-app/packages/challenge_api/.openapi-generator \
		mobile-app/packages/challenge_api/.openapi-generator-ignore \
		mobile-app/packages/challenge_api/.gitignore \
		mobile-app/packages/challenge_api/.travis.yml \
		mobile-app/packages/challenge_api/git_push.sh \
		mobile-app/packages/challenge_api/pubspec.yaml.bak \
		mobile-app/packages/challenge_api/README.md
	printf '%s\n' \
		'analyzer:' \
		'  errors:' \
		'    deprecated_member_use: ignore' \
		'    deprecated_member_use_from_same_package: ignore' \
		> mobile-app/packages/challenge_api/analysis_options.yaml

generate-check: generate
	git diff --exit-code HEAD -- server-app/app/generated/models.py mobile-app/packages/challenge_api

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
