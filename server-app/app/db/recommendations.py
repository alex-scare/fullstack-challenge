from __future__ import annotations

import sqlite3
from collections.abc import Iterable
from dataclasses import dataclass

from app.ingestion.models import OrderRecommendationRow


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
) -> list[RecommendationRecord]:
    params: list[object] = [store_id, ordering_day]
    cursor_clause = ""
    if after_item_number is not None:
        cursor_clause = "AND recommendations.item_number > ?"
        params.append(after_item_number)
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
            {cursor_clause}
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
