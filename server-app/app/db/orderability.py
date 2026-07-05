from __future__ import annotations

import sqlite3
from collections.abc import Iterable

from app.ingestion.models import OrderableItemRow


def upsert_orderable_items(
    connection: sqlite3.Connection,
    rows: Iterable[OrderableItemRow],
) -> None:
    connection.executemany(
        """
        INSERT INTO orderable_items (
            store_id,
            item_number,
            ordering_day,
            delivery_day,
            purchase_price,
            suggested_retail_price,
            profit_margin,
            tags,
            category
        )
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
        ON CONFLICT(store_id, item_number, ordering_day) DO UPDATE SET
            delivery_day = excluded.delivery_day,
            purchase_price = excluded.purchase_price,
            suggested_retail_price = excluded.suggested_retail_price,
            profit_margin = excluded.profit_margin,
            tags = excluded.tags,
            category = excluded.category
        """,
        (
            (
                row.store_id,
                row.item_number,
                row.ordering_day,
                row.delivery_day,
                row.purchase_price,
                row.suggested_retail_price,
                row.profit_margin,
                row.tags,
                row.category,
            )
            for row in rows
        ),
    )
