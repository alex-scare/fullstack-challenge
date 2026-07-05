import sqlite3

import pytest

from app.core.config import Settings
from app.db.session import check_database_ready, initialize_database


def test_initialize_database_creates_empty_schema(tmp_path) -> None:
    settings = Settings(database_path=tmp_path / "backend.sqlite3")

    initialize_database(settings)
    initialize_database(settings)

    with sqlite3.connect(settings.database_path) as connection:
        table_names = {
            row[0]
            for row in connection.execute(
                "SELECT name FROM sqlite_master WHERE type = 'table'"
            )
        }

        assert {
            "stores",
            "items",
            "inventory",
            "orderable_items",
            "order_recommendations",
            "ingestion_runs",
        }.issubset(table_names)

        for table_name in (
            "stores",
            "items",
            "inventory",
            "orderable_items",
            "order_recommendations",
            "ingestion_runs",
        ):
            count = connection.execute(f"SELECT COUNT(*) FROM {table_name}").fetchone()
            assert count == (0,)

    assert check_database_ready(settings) is True


def test_operational_tables_enforce_store_and_item_foreign_keys(tmp_path) -> None:
    settings = Settings(database_path=tmp_path / "backend.sqlite3")
    initialize_database(settings)

    with sqlite3.connect(settings.database_path) as connection:
        connection.execute("PRAGMA foreign_keys = ON")
        connection.execute("""
            INSERT INTO items (
                item_number,
                name,
                category,
                is_bio,
                purchase_price,
                suggested_retail_price
            )
            VALUES (1001, 'Apple', 'Fruits', 0, 1.0, 1.5)
            """)
        connection.execute(
            "INSERT INTO stores (store_id, display_name) VALUES ('store_a', 'store_a')"
        )
        connection.execute("""
            INSERT INTO inventory (store_id, item_number, day, quantity)
            VALUES ('store_a', 1001, '2024-01-01', 4.0)
            """)

        with pytest.raises(sqlite3.IntegrityError):
            connection.execute("""
                INSERT INTO inventory (store_id, item_number, day, quantity)
                VALUES ('missing_store', 1001, '2024-01-01', 4.0)
                """)

        with pytest.raises(sqlite3.IntegrityError):
            connection.execute("""
                INSERT INTO inventory (store_id, item_number, day, quantity)
                VALUES ('store_a', 9999, '2024-01-01', 4.0)
                """)
