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
    try:
        with sqlite3.connect(settings.database_path) as connection:
            connection.execute("SELECT 1")
    except sqlite3.Error:
        return False

    return True
