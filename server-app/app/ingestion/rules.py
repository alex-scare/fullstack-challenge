from __future__ import annotations

from collections.abc import Callable, Hashable
from typing import TypeVar

from app.ingestion.models import (
    CsvUpload,
    EntityBatch,
    EntityName,
    InventoryRow,
    ItemRow,
    OrderableItemRow,
    OrderRecommendationRow,
    ParsedRows,
    RowWarning,
)

ParsedRow = TypeVar("ParsedRow")
NaturalKey = TypeVar("NaturalKey", bound=Hashable)


def build_item_batch(
    upload: CsvUpload,
    parsed: ParsedRows[ItemRow],
) -> EntityBatch[ItemRow]:
    return _dedupe_batch(
        entity="items",
        upload=upload,
        parsed=parsed,
        key_for=lambda row: row.item_number,
        duplicate_reason="duplicate item_number",
    )


def build_orderable_item_batch(
    upload: CsvUpload,
    parsed: ParsedRows[OrderableItemRow],
    known_items: set[int],
) -> EntityBatch[OrderableItemRow]:
    return _referenced_dedupe_batch(
        entity="orderable_items",
        upload=upload,
        parsed=parsed,
        known_items=known_items,
        key_for=lambda row: (row.store_id, row.item_number, row.ordering_day),
    )


def build_inventory_batch(
    upload: CsvUpload,
    parsed: ParsedRows[InventoryRow],
    known_items: set[int],
) -> EntityBatch[InventoryRow]:
    return _referenced_dedupe_batch(
        entity="inventory",
        upload=upload,
        parsed=parsed,
        known_items=known_items,
        key_for=lambda row: (row.store_id, row.item_number, row.day),
    )


def build_order_recommendation_batch(
    upload: CsvUpload,
    parsed: ParsedRows[OrderRecommendationRow],
    known_items: set[int],
) -> EntityBatch[OrderRecommendationRow]:
    return _referenced_dedupe_batch(
        entity="order_recommendations",
        upload=upload,
        parsed=parsed,
        known_items=known_items,
        key_for=lambda row: (row.store_id, row.item_number, row.ordering_day),
    )


def _referenced_dedupe_batch(
    entity: EntityName,
    upload: CsvUpload,
    parsed: ParsedRows[ParsedRow],
    known_items: set[int],
    key_for: Callable[[ParsedRow], NaturalKey],
) -> EntityBatch[ParsedRow]:
    warnings = list(parsed.warnings)
    ref_valid_rows: list[ParsedRow] = []

    for row in parsed.rows:
        item_number = getattr(row, "item_number")
        if item_number not in known_items:
            warnings.append(
                RowWarning(
                    entity=entity,
                    filename=upload.filename,
                    row_number=getattr(row, "row_number"),
                    reason=f"missing item reference {item_number}",
                )
            )
            continue
        ref_valid_rows.append(row)

    return _dedupe_rows(
        entity=entity,
        upload=upload,
        rows=tuple(ref_valid_rows),
        failed_rows=len(warnings),
        warnings=warnings,
        key_for=key_for,
        duplicate_reason="duplicate natural key",
    )


def _dedupe_batch(
    entity: EntityName,
    upload: CsvUpload,
    parsed: ParsedRows[ParsedRow],
    key_for: Callable[[ParsedRow], NaturalKey],
    duplicate_reason: str,
) -> EntityBatch[ParsedRow]:
    return _dedupe_rows(
        entity=entity,
        upload=upload,
        rows=parsed.rows,
        failed_rows=len(parsed.warnings),
        warnings=list(parsed.warnings),
        key_for=key_for,
        duplicate_reason=duplicate_reason,
    )


def _dedupe_rows(
    entity: EntityName,
    upload: CsvUpload,
    rows: tuple[ParsedRow, ...],
    failed_rows: int,
    warnings: list[RowWarning],
    key_for: Callable[[ParsedRow], NaturalKey],
    duplicate_reason: str,
) -> EntityBatch[ParsedRow]:
    rows_by_key: dict[NaturalKey, ParsedRow] = {}
    duplicate_rows = 0

    for row in rows:
        key = key_for(row)
        if key in rows_by_key:
            duplicate_rows += 1
            warnings.append(
                RowWarning(
                    entity=entity,
                    filename=upload.filename,
                    row_number=getattr(row, "row_number"),
                    reason=duplicate_reason,
                )
            )
        rows_by_key[key] = row

    return EntityBatch(
        entity=entity,
        upload=upload,
        rows=tuple(rows_by_key.values()),
        failed_rows=failed_rows,
        duplicate_rows=duplicate_rows,
        warnings=tuple(warnings),
    )
