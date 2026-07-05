from __future__ import annotations

import sqlite3
from collections.abc import Iterable

from app.ingestion.models import InventoryRow


def upsert_inventory(
    connection: sqlite3.Connection,
    rows: Iterable[InventoryRow],
) -> None:
    connection.executemany(
        """
        INSERT INTO inventory (store_id, item_number, day, quantity)
        VALUES (?, ?, ?, ?)
        ON CONFLICT(store_id, item_number, day) DO UPDATE SET
            quantity = excluded.quantity
        """,
        (
            (
                row.store_id,
                row.item_number,
                row.day,
                row.quantity,
            )
            for row in rows
        ),
    )
