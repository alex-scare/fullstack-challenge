# Fullstack Challenge Solution

## Quick start

From this directory, build and run the backend:

```bash
make docker-build
make docker-run
```

In another terminal, load the included challenge CSV files through the backend API:

```bash
make ingest-defaults
```

Then start an iOS Simulator or Android Emulator and run the Flutter app:

```bash
cd mobile-app
flutter pub get
dart run build_runner build
flutter run
```

The app defaults to `API_BASE_URL=http://localhost:8000` and `API_TOKEN=admin-token`. On Android Emulator, pass `--dart-define=API_BASE_URL=http://10.0.2.2:8000` to `flutter run`.

Reviewer smoke path:

```bash
make docker-build
make docker-run
make ingest-defaults
cd mobile-app
flutter run
```

Use separate terminals for the long-running backend container and the Flutter app.

## Stack breakdown

- **API contract:** OpenAPI 3.0.3 in `api-contract/openapi.yaml`. It is the source of truth for REST DTOs and the generated Dart API client.
- **Backend:** Python, FastAPI, Pydantic v2 DTOs, async route handlers, demo bearer-token auth, store-scoped access checks, structured logs, health/readiness endpoints.
- **Persistence:** SQLite with a handwritten `schema.sql` applied on startup. The app uses raw SQL data-access modules and does not require Alembic or ORM-owned schema generation.
- **CSV ingestion:** Synchronous admin endpoint accepting multipart CSV uploads for items, orderable items, inventory, and precomputed recommendations.
- **Mobile:** Flutter/Dart with `hooks_riverpod`, `riverpod_generator`, Freezed state, and a generated OpenAPI client package.
- **Testing:** Pytest backend tests cover ingestion, idempotency, store isolation, filtering, pagination, and contract generation. Flutter tests cover the mobile app shell.

SQLite is intentional for this assessment. The task requires the reviewer to be able to build the backend image and run it with a simple `docker run` flow. PostgreSQL would be closer to a production FreshFlow-style stack, but it would require Docker Compose, an external database, or extra setup. For this submission, SQLite keeps the required reviewer path self-contained while still preserving explicit schema ownership, foreign keys, ingestion idempotency, and store-scoped queries.

## API contract

`api-contract/openapi.yaml` is the source of truth for REST DTOs and the mobile API client. The contract uses OpenAPI 3.0.3 because OpenAPI Generator's 3.1 support is still marked beta.

Generate code after changing the contract:

```bash
make generate
make generate-check
```

The Makefile delegates model/client generation directly to existing tools:

- Python Pydantic DTOs: `datamodel-code-generator`
- Dart DTO/client package: OpenAPI Generator CLI

Generated outputs:

- `server-app/app/generated/models.py`
- `mobile-app/packages/challenge_api`

FastAPI routers, business logic, database code, and domain models are handwritten.

## Backend

The backend is a FastAPI service with SQLite persistence. It starts empty, applies the SQLite schema on startup, and exposes:

- `GET /healthz`
- `GET /readyz`
- `POST /v1/admin/ingestions/csv`
- `GET /v1/stores`
- `GET /v1/stores/{store_id}/recommendation-categories`
- `GET /v1/stores/{store_id}/recommendations`

Build and run the container:

```bash
make docker-build
make docker-run
```

Equivalent raw Docker commands:

```bash
docker build -t challenge-backend:local server-app
docker run --rm -p 8000:8000 -e DATABASE_PATH=/tmp/backend.sqlite3 challenge-backend:local
```

Or run locally after installing backend dependencies:

```bash
cd server-app
python -m venv .venv
. .venv/bin/activate
pip install -r requirements.txt
fastapi run app/main.py --host 0.0.0.0 --port 8000
```

Load the included default CSVs from `data/default/` through the running backend:

```bash
make ingest-defaults
```

`make ingest-all` is an alias for the same four-file import. Both commands call:

```text
POST /v1/admin/ingestions/csv
```

with multipart file fields named `items`, `orderable_items`, `inventory`, and `order_recommendations`.

The ingestion endpoint accepts any subset of the recognized CSV fields and rejects unknown multipart fields. The demo admin token is `admin-token`. Store-scoped demo tokens use `store-token:<store_id>` and cannot call admin ingestion endpoints; `GET /v1/stores` returns only stores visible to the token.

Demo token behavior:

- `admin-token`: can ingest CSV files and read all ingested stores/recommendations.
- `store-token:store_a`: can read only `store_a`.
- `store-token:<any_store_id>`: can read only that exact normalized store ID when data exists.
- Missing or unknown bearer tokens are rejected.

Recommendations are scoped by store and `ordering_day`. Rows join the imported item catalog, orderability, inventory, and precomputed recommendations. Recommendation responses support server-side filters and deterministic keyset pagination through `next_page_token`.

Run backend checks:

```bash
cd server-app
pip install -r requirements-dev.txt
cd ..
make backend-check
make backend-test
```

`make backend-test` includes ingestion, idempotency, stores, tenant access, recommendation filtering/pagination, health/readiness, middleware, generation, and container smoke coverage. The Testcontainers smoke test skips itself when Docker is unavailable.

## Mobile app

`mobile-app` targets Flutter 3.44.4 and Dart 3.12.2. The repository includes `.fvmrc` for FVM users, but the Make targets use `flutter` so a normal Flutter installation works too.

The app depends on the generated OpenAPI package at `packages/challenge_api` through a local path dependency. Handwritten Flutter code wires the generated client through Riverpod providers in `lib/api/api_providers.dart`.

Flutter app state uses `hooks_riverpod` plus generated Riverpod providers. Recommendation list state is a Freezed immutable value in `lib/recommendations/data/recommendations_controller.dart`; recommendation UI widgets live under `lib/recommendations/widgets/`.

Runtime API configuration uses Dart defines:

- `API_BASE_URL`, default `http://localhost:8000`
- `API_TOKEN`, default `admin-token`

Run the app:

```bash
cd mobile-app
flutter pub get
dart run build_runner build
flutter run
```

Override the demo token or URL when needed:

```bash
flutter run \
  --dart-define=API_BASE_URL=http://localhost:8000 \
  --dart-define=API_TOKEN=store-token:store_a
```

`flutter_lints` is pinned to 5.0.0 because 6.x pulls `strict_top_level_inference`, which can still warn in current analyzer integrations.

From the repository root, the same verification is available through:

```bash
make mobile-generate
make mobile-check
make mobile-test
```

## Final verification

Recommended pre-submission checks from this directory:

```bash
make generate-check
make backend-check
make backend-test
make mobile-generate
make mobile-check
make mobile-test
```

For an end-to-end manual check:

```bash
make docker-build
make docker-run
make ingest-defaults
cd mobile-app
flutter run
```

## Out of scope

The implementation intentionally keeps the reviewer path small and self-contained. It does not include PostgreSQL, Docker Compose, real OAuth/JWT issuance, a login flow, background workers, queue/pub-sub infrastructure, Terraform/GCP resources, Prometheus metrics, a document database, offline mobile persistence, order editing, or order submission. Those are production-relevant extensions, but not required for the challenge MVP.
