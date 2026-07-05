from __future__ import annotations

import sqlite3
from collections.abc import Iterable

from app.ingestion.models import OrderRecommendationRow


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
