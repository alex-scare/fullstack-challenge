from __future__ import annotations

import sqlite3
from collections.abc import Iterable
from dataclasses import dataclass
from datetime import date

from app.ingestion.models import OrderRecommendationRow


@dataclass(frozen=True)
class RecommendationFilters:
    item_number: int | None = None
    name: str | None = None
    category: str | None = None
    is_bio: bool | None = None
    inventory_quantity_min: float | None = None
    inventory_quantity_max: float | None = None
    recommended_quantity_min: int | None = None
    recommended_quantity_max: int | None = None
    delivery_day: date | None = None

    def token_payload(self) -> dict[str, object]:
        payload: dict[str, object] = {}
        if self.item_number is not None:
            payload["item_number"] = self.item_number
        if self.name is not None:
            payload["name"] = self.name
        if self.category is not None:
            payload["category"] = self.category
        if self.is_bio is not None:
            payload["is_bio"] = self.is_bio
        if self.inventory_quantity_min is not None:
            payload["inventory_quantity_min"] = self.inventory_quantity_min
        if self.inventory_quantity_max is not None:
            payload["inventory_quantity_max"] = self.inventory_quantity_max
        if self.recommended_quantity_min is not None:
            payload["recommended_quantity_min"] = self.recommended_quantity_min
        if self.recommended_quantity_max is not None:
            payload["recommended_quantity_max"] = self.recommended_quantity_max
        if self.delivery_day is not None:
            payload["delivery_day"] = self.delivery_day.isoformat()
        return payload


@dataclass(frozen=True)
class RecommendationRecord:
    item_number: int
    name: str
    category: str
    is_bio: bool
    inventory_quantity: float
    recommended_quantity: int
    delivery_day: str


def upsert_order_recommendations(
    connection: sqlite3.Connection,
    rows: Iterable[OrderRecommendationRow],
) -> None:
    connection.executemany(
        """
        INSERT INTO order_recommendations (
            store_id,
            item_number,
            ordering_day,
            delivery_day,
            recommended_quantity
        )
        VALUES (?, ?, ?, ?, ?)
        ON CONFLICT(store_id, item_number, ordering_day) DO UPDATE SET
            delivery_day = excluded.delivery_day,
            recommended_quantity = excluded.recommended_quantity
        """,
        (
            (
                row.store_id,
                row.item_number,
                row.ordering_day,
                row.delivery_day,
                row.recommended_quantity,
            )
            for row in rows
        ),
    )


def list_recommendation_records(
    connection: sqlite3.Connection,
    store_id: str,
    ordering_day: str,
    limit: int,
    after_item_number: int | None,
    filters: RecommendationFilters,
) -> list[RecommendationRecord]:
    params: list[object] = [store_id, ordering_day]
    clauses: list[str] = []
    if after_item_number is not None:
        clauses.append("recommendations.item_number > ?")
        params.append(after_item_number)
    _append_filter_clauses(filters, clauses, params)
    params.append(limit)

    rows = connection.execute(
        f"""
        SELECT
            recommendations.item_number,
            items.name,
            COALESCE(orderable_items.category, items.category) AS category,
            items.is_bio,
            inventory.quantity,
            recommendations.recommended_quantity,
            recommendations.delivery_day
        FROM order_recommendations AS recommendations
        JOIN items
            ON items.item_number = recommendations.item_number
        JOIN orderable_items
            ON orderable_items.store_id = recommendations.store_id
            AND orderable_items.item_number = recommendations.item_number
            AND orderable_items.ordering_day = recommendations.ordering_day
        JOIN inventory
            ON inventory.store_id = recommendations.store_id
            AND inventory.item_number = recommendations.item_number
            AND inventory.day = recommendations.ordering_day
        WHERE recommendations.store_id = ?
            AND recommendations.ordering_day = ?
            {_where_suffix(clauses)}
        ORDER BY recommendations.item_number
        LIMIT ?
        """,
        params,
    )

    return [
        RecommendationRecord(
            item_number=row[0],
            name=row[1],
            category=row[2],
            is_bio=bool(row[3]),
            inventory_quantity=row[4],
            recommended_quantity=row[5],
            delivery_day=row[6],
        )
        for row in rows
    ]


def list_recommendation_categories(
    connection: sqlite3.Connection,
    store_id: str,
    ordering_day: str,
) -> list[str]:
    return [
        row[0]
        for row in connection.execute(
            """
            SELECT DISTINCT COALESCE(orderable_items.category, items.category) AS category
            FROM order_recommendations AS recommendations
            JOIN items
                ON items.item_number = recommendations.item_number
            JOIN orderable_items
                ON orderable_items.store_id = recommendations.store_id
                AND orderable_items.item_number = recommendations.item_number
                AND orderable_items.ordering_day = recommendations.ordering_day
            JOIN inventory
                ON inventory.store_id = recommendations.store_id
                AND inventory.item_number = recommendations.item_number
                AND inventory.day = recommendations.ordering_day
            WHERE recommendations.store_id = ?
                AND recommendations.ordering_day = ?
            ORDER BY category
            """,
            (store_id, ordering_day),
        )
    ]


def _append_filter_clauses(
    filters: RecommendationFilters,
    clauses: list[str],
    params: list[object],
) -> None:
    if filters.item_number is not None:
        clauses.append("recommendations.item_number = ?")
        params.append(filters.item_number)
    if filters.name is not None:
        clauses.append("LOWER(items.name) LIKE ?")
        params.append(f"%{filters.name.lower()}%")
    if filters.category is not None:
        clauses.append("COALESCE(orderable_items.category, items.category) = ?")
        params.append(filters.category)
    if filters.is_bio is not None:
        clauses.append("items.is_bio = ?")
        params.append(1 if filters.is_bio else 0)
    if filters.inventory_quantity_min is not None:
        clauses.append("inventory.quantity >= ?")
        params.append(filters.inventory_quantity_min)
    if filters.inventory_quantity_max is not None:
        clauses.append("inventory.quantity <= ?")
        params.append(filters.inventory_quantity_max)
    if filters.recommended_quantity_min is not None:
        clauses.append("recommendations.recommended_quantity >= ?")
        params.append(filters.recommended_quantity_min)
    if filters.recommended_quantity_max is not None:
        clauses.append("recommendations.recommended_quantity <= ?")
        params.append(filters.recommended_quantity_max)
    if filters.delivery_day is not None:
        clauses.append("recommendations.delivery_day = ?")
        params.append(filters.delivery_day.isoformat())


def _where_suffix(clauses: list[str]) -> str:
    if not clauses:
        return ""
    return "AND " + "\n            AND ".join(clauses)
