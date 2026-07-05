from __future__ import annotations

import sqlite3
from collections.abc import Iterable

from app.ingestion.models import ItemRow


def load_item_numbers(connection: sqlite3.Connection) -> set[int]:
    return {row[0] for row in connection.execute("SELECT item_number FROM items")}


def upsert_items(connection: sqlite3.Connection, rows: Iterable[ItemRow]) -> None:
    connection.executemany(
        """
        INSERT INTO items (
            item_number,
            name,
            category,
            is_bio,
            purchase_price,
            suggested_retail_price
        )
        VALUES (?, ?, ?, ?, ?, ?)
        ON CONFLICT(item_number) DO UPDATE SET
            name = excluded.name,
            category = excluded.category,
            is_bio = excluded.is_bio,
            purchase_price = excluded.purchase_price,
            suggested_retail_price = excluded.suggested_retail_price
        """,
        (
            (
                row.item_number,
                row.name,
                row.category,
                1 if row.is_bio else 0,
                row.purchase_price,
                row.suggested_retail_price,
            )
            for row in rows
        ),
    )
