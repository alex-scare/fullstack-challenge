from __future__ import annotations

import csv
from collections.abc import Callable
from datetime import date
from io import StringIO
from typing import TypeVar

from app.ingestion.models import (
    CsvRecord,
    CsvUpload,
    EntityName,
    EXPECTED_HEADERS,
    IngestionInputError,
    InventoryRow,
    ItemRow,
    OrderableItemRow,
    OrderRecommendationRow,
    ParsedRows,
    RowWarning,
)

ParsedRow = TypeVar("ParsedRow")


def parse_items(upload: CsvUpload) -> ParsedRows[ItemRow]:
    return _parse_records("items", upload, _parse_item)


def parse_orderable_items(upload: CsvUpload) -> ParsedRows[OrderableItemRow]:
    return _parse_records("orderable_items", upload, _parse_orderable_item)


def parse_inventory(upload: CsvUpload) -> ParsedRows[InventoryRow]:
    return _parse_records("inventory", upload, _parse_inventory_row)


def parse_order_recommendations(
    upload: CsvUpload,
) -> ParsedRows[OrderRecommendationRow]:
    return _parse_records(
        "order_recommendations",
        upload,
        _parse_order_recommendation,
    )


def _parse_records(
    entity: EntityName,
    upload: CsvUpload,
    parse_record: Callable[[CsvRecord], ParsedRow],
) -> ParsedRows[ParsedRow]:
    parsed_rows: list[ParsedRow] = []
    warnings: list[RowWarning] = []

    for record in _read_csv(entity, upload):
        try:
            parsed_rows.append(parse_record(record))
        except ValueError as exc:
            warnings.append(_warning(entity, upload, record.row_number, str(exc)))

    return ParsedRows(rows=tuple(parsed_rows), warnings=tuple(warnings))


def _read_csv(entity: EntityName, upload: CsvUpload) -> tuple[CsvRecord, ...]:
    text = upload.content.decode("utf-8-sig")
    reader = csv.DictReader(StringIO(text))
    expected_headers = EXPECTED_HEADERS[entity]
    if reader.fieldnames != list(expected_headers):
        raise IngestionInputError(
            f"{entity} CSV headers must be: {', '.join(expected_headers)}"
        )
    return tuple(
        CsvRecord(row_number=row_number, values=row)
        for row_number, row in enumerate(reader, start=2)
    )


def _parse_item(record: CsvRecord) -> ItemRow:
    row = record.values
    return ItemRow(
        row_number=record.row_number,
        item_number=_required_int(row, "item_number"),
        name=_required_text(row, "name"),
        category=_required_dictionary_value(row, "category"),
        is_bio=_required_bool(row, "is_bio"),
        purchase_price=_optional_float(row, "purchase_price"),
        suggested_retail_price=_optional_float(row, "suggested_retail_price"),
    )


def _parse_orderable_item(record: CsvRecord) -> OrderableItemRow:
    row = record.values
    return OrderableItemRow(
        row_number=record.row_number,
        store_id=_required_store_id(row),
        item_number=_required_int(row, "item_number"),
        ordering_day=_required_date(row, "ordering_day"),
        delivery_day=_required_date(row, "delivery_day"),
        purchase_price=_optional_float(row, "purchase_price"),
        suggested_retail_price=_optional_float(row, "suggested_retail_price"),
        profit_margin=_optional_float(row, "profit_margin"),
        tags=_optional_text(row, "tags"),
        category=_optional_dictionary_value(row, "category"),
    )


def _parse_inventory_row(record: CsvRecord) -> InventoryRow:
    row = record.values
    return InventoryRow(
        row_number=record.row_number,
        store_id=_required_store_id(row),
        item_number=_required_int(row, "item_number"),
        day=_required_date(row, "day"),
        quantity=_required_float(row, "quantity"),
    )


def _parse_order_recommendation(record: CsvRecord) -> OrderRecommendationRow:
    row = record.values
    return OrderRecommendationRow(
        row_number=record.row_number,
        store_id=_required_store_id(row),
        item_number=_required_int(row, "item_number"),
        ordering_day=_required_date(row, "ordering_day"),
        delivery_day=_required_date(row, "delivery_day"),
        recommended_quantity=_required_int(row, "recommended_quantity"),
    )


def _required_text(row: dict[str, str], field: str) -> str:
    value = row[field].strip()
    if value == "":
        raise ValueError(f"missing {field}")
    return value


def _required_store_id(row: dict[str, str]) -> str:
    return _required_text(row, "store_id").lower()


def _optional_text(row: dict[str, str], field: str) -> str | None:
    value = row[field].strip()
    if value == "":
        return None
    return value


def _required_dictionary_value(row: dict[str, str], field: str) -> str:
    return _required_text(row, field).lower()


def _optional_dictionary_value(row: dict[str, str], field: str) -> str | None:
    value = _optional_text(row, field)
    if value is None:
        return None
    return value.lower()


def _required_int(row: dict[str, str], field: str) -> int:
    value = _required_text(row, field)
    try:
        parsed = float(value)
    except ValueError as exc:
        raise ValueError(f"invalid integer {field}") from exc

    if not parsed.is_integer():
        raise ValueError(f"invalid integer {field}")
    return int(parsed)


def _required_float(row: dict[str, str], field: str) -> float:
    value = _required_text(row, field)
    try:
        return float(value)
    except ValueError as exc:
        raise ValueError(f"invalid number {field}") from exc


def _optional_float(row: dict[str, str], field: str) -> float | None:
    value = row[field].strip()
    if value == "":
        return None
    try:
        return float(value)
    except ValueError as exc:
        raise ValueError(f"invalid number {field}") from exc


def _required_bool(row: dict[str, str], field: str) -> bool:
    value = _required_text(row, field).lower()
    if value == "true":
        return True
    if value == "false":
        return False
    raise ValueError(f"invalid boolean {field}")


def _required_date(row: dict[str, str], field: str) -> str:
    value = _required_text(row, field)
    try:
        date.fromisoformat(value)
    except ValueError as exc:
        raise ValueError(f"invalid date {field}") from exc
    return value


def _warning(
    entity: EntityName,
    upload: CsvUpload,
    row_number: int,
    reason: str,
) -> RowWarning:
    return RowWarning(
        entity=entity,
        filename=upload.filename,
        row_number=row_number,
        reason=reason,
    )
