import sqlite3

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
            "items",
            "inventory",
            "orderable_items",
            "order_recommendations",
            "ingestion_runs",
        }.issubset(table_names)

        for table_name in (
            "items",
            "inventory",
            "orderable_items",
            "order_recommendations",
            "ingestion_runs",
        ):
            count = connection.execute(f"SELECT COUNT(*) FROM {table_name}").fetchone()
            assert count == (0,)

    assert check_database_ready(settings) is True
