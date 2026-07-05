from __future__ import annotations

import sqlite3
from collections.abc import Iterable


def upsert_store_ids(
    connection: sqlite3.Connection,
    store_ids: Iterable[str],
) -> None:
    connection.executemany(
        """
        INSERT INTO stores (store_id, display_name)
        VALUES (?, ?)
        ON CONFLICT(store_id) DO NOTHING
        """,
        ((store_id, store_id) for store_id in sorted(set(store_ids))),
    )


def list_store_ids(connection: sqlite3.Connection) -> list[str]:
    return [row[0] for row in connection.execute("""
            SELECT store_id
            FROM stores
            ORDER BY store_id
            """)]
