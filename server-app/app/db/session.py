import sqlite3
from pathlib import Path

from app.core.config import Settings

SCHEMA_PATH = Path(__file__).with_name("schema.sql")


def initialize_database(settings: Settings) -> None:
    settings.database_path.parent.mkdir(parents=True, exist_ok=True)
    schema = SCHEMA_PATH.read_text(encoding="utf-8")

    with sqlite3.connect(settings.database_path) as connection:
        connection.executescript(schema)
        connection.commit()


def check_database_ready(settings: Settings) -> bool:
    if not settings.database_path.exists():
        return False

    try:
        database_uri = f"file:{settings.database_path.resolve()}?mode=ro"
        with sqlite3.connect(database_uri, uri=True) as connection:
            rows = connection.execute(
                """
                SELECT name
                FROM sqlite_master
                WHERE type = 'table'
                    AND name IN (
                        'stores',
                        'items',
                        'inventory',
                        'orderable_items',
                        'order_recommendations',
                        'ingestion_runs'
                    )
                """
            ).fetchall()
    except sqlite3.Error:
        return False

    table_names = {row[0] for row in rows}
    return table_names == {
        "stores",
        "items",
        "inventory",
        "orderable_items",
        "order_recommendations",
        "ingestion_runs",
    }
