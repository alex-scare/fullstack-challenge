from __future__ import annotations

import json
import logging
import sqlite3
from typing import Any, Mapping

from app.core.config import Settings
from app.db import (
    catalog,
    import_runs,
    inventory,
    orderability,
    recommendations,
    stores as store_db,
)
from app.generated.models import EntityIngestionResult, IngestionResponse
from app.ingestion.models import (
    CsvUpload,
    ENTITY_ORDER,
    EntityBatch,
    EntityName,
    IngestionInputError,
    RowWarning,
)
from app.ingestion.parsing import (
    parse_inventory,
    parse_items,
    parse_order_recommendations,
    parse_orderable_items,
)
from app.ingestion.rules import (
    build_inventory_batch,
    build_item_batch,
    build_order_recommendation_batch,
    build_orderable_item_batch,
)

logger = logging.getLogger("app.ingestion")


def ingest_csv_files(
    settings: Settings,
    uploads: Mapping[str, CsvUpload],
) -> IngestionResponse:
    selected_entities = _selected_entities(uploads)
    results: list[EntityIngestionResult] = []

    with sqlite3.connect(settings.database_path) as connection:
        connection.execute("PRAGMA foreign_keys = ON")
        with connection:
            if "items" in selected_entities:
                batch = build_item_batch(
                    uploads["items"],
                    parse_items(uploads["items"]),
                )
                catalog.upsert_items(connection, batch.rows)
                _record_batch(connection, batch, results)

            known_items = catalog.load_item_numbers(connection)

            if "orderable_items" in selected_entities:
                upload = uploads["orderable_items"]
                parsed = parse_orderable_items(upload)
                store_db.upsert_store_ids(
                    connection,
                    (row.store_id for row in parsed.rows),
                )
                batch = build_orderable_item_batch(
                    upload,
                    parsed,
                    known_items,
                )
                orderability.upsert_orderable_items(connection, batch.rows)
                _record_batch(connection, batch, results)

            if "inventory" in selected_entities:
                upload = uploads["inventory"]
                parsed = parse_inventory(upload)
                store_db.upsert_store_ids(
                    connection,
                    (row.store_id for row in parsed.rows),
                )
                batch = build_inventory_batch(upload, parsed, known_items)
                inventory.upsert_inventory(connection, batch.rows)
                _record_batch(connection, batch, results)

            if "order_recommendations" in selected_entities:
                upload = uploads["order_recommendations"]
                parsed = parse_order_recommendations(upload)
                store_db.upsert_store_ids(
                    connection,
                    (row.store_id for row in parsed.rows),
                )
                batch = build_order_recommendation_batch(
                    upload,
                    parsed,
                    known_items,
                )
                recommendations.upsert_order_recommendations(connection, batch.rows)
                _record_batch(connection, batch, results)

    return IngestionResponse(entities=results)


def _selected_entities(uploads: Mapping[str, CsvUpload]) -> tuple[EntityName, ...]:
    known_entities = set(ENTITY_ORDER)
    unknown_entities = sorted(set(uploads) - known_entities)
    if unknown_entities:
        raise IngestionInputError(
            f"Unknown CSV file fields: {', '.join(unknown_entities)}"
        )

    selected_entities: list[EntityName] = []
    for entity in ENTITY_ORDER:
        if entity in uploads:
            selected_entities.append(entity)

    if not selected_entities:
        raise IngestionInputError("At least one recognized CSV file is required")

    return tuple(selected_entities)


def _record_batch(
    connection: sqlite3.Connection,
    batch: EntityBatch[Any],
    results: list[EntityIngestionResult],
) -> None:
    for warning in sorted(batch.warnings, key=lambda item: item.row_number):
        _log_row_warning(warning)

    import_runs.save_import_run(connection, batch)
    results.append(
        EntityIngestionResult(
            entity=batch.entity,
            processed_rows=batch.processed_rows,
            failed_rows=batch.failed_rows,
            duplicate_rows=batch.duplicate_rows,
            warning_rows=batch.warning_rows,
        )
    )


def _log_row_warning(warning: RowWarning) -> None:
    logger.warning(
        json.dumps(
            {
                "event": "csv_row_warning",
                "entity": warning.entity,
                "filename": warning.filename,
                "row_number": warning.row_number,
                "reason": warning.reason,
            }
        )
    )
