from __future__ import annotations

from dataclasses import dataclass
from typing import Generic, Literal, TypeVar

EntityName = Literal["items", "orderable_items", "inventory", "order_recommendations"]

ENTITY_ORDER: tuple[EntityName, ...] = (
    "items",
    "orderable_items",
    "inventory",
    "order_recommendations",
)

EXPECTED_HEADERS: dict[EntityName, tuple[str, ...]] = {
    "items": (
        "item_number",
        "name",
        "category",
        "is_bio",
        "purchase_price",
        "suggested_retail_price",
    ),
    "orderable_items": (
        "store_id",
        "item_number",
        "ordering_day",
        "delivery_day",
        "purchase_price",
        "suggested_retail_price",
        "profit_margin",
        "tags",
        "category",
    ),
    "inventory": ("store_id", "item_number", "day", "quantity"),
    "order_recommendations": (
        "store_id",
        "item_number",
        "ordering_day",
        "delivery_day",
        "recommended_quantity",
    ),
}


class IngestionInputError(ValueError):
    pass


@dataclass(frozen=True)
class CsvUpload:
    filename: str
    content: bytes


@dataclass(frozen=True)
class CsvRecord:
    row_number: int
    values: dict[str, str]


@dataclass(frozen=True)
class RowWarning:
    entity: EntityName
    filename: str
    row_number: int
    reason: str


@dataclass(frozen=True)
class ItemRow:
    row_number: int
    item_number: int
    name: str
    category: str
    is_bio: bool
    purchase_price: float | None
    suggested_retail_price: float | None


@dataclass(frozen=True)
class OrderableItemRow:
    row_number: int
    store_id: str
    item_number: int
    ordering_day: str
    delivery_day: str
    purchase_price: float | None
    suggested_retail_price: float | None
    profit_margin: float | None
    tags: str | None
    category: str | None


@dataclass(frozen=True)
class InventoryRow:
    row_number: int
    store_id: str
    item_number: int
    day: str
    quantity: float


@dataclass(frozen=True)
class OrderRecommendationRow:
    row_number: int
    store_id: str
    item_number: int
    ordering_day: str
    delivery_day: str
    recommended_quantity: int


ParsedRow = TypeVar("ParsedRow")


@dataclass(frozen=True)
class ParsedRows(Generic[ParsedRow]):
    rows: tuple[ParsedRow, ...]
    warnings: tuple[RowWarning, ...]


@dataclass(frozen=True)
class EntityBatch(Generic[ParsedRow]):
    entity: EntityName
    upload: CsvUpload
    rows: tuple[ParsedRow, ...]
    failed_rows: int
    duplicate_rows: int
    warnings: tuple[RowWarning, ...]

    @property
    def processed_rows(self) -> int:
        return len(self.rows)

    @property
    def warning_rows(self) -> int:
        return self.failed_rows + self.duplicate_rows
