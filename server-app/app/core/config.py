from dataclasses import dataclass
from functools import lru_cache
import os
from pathlib import Path


@dataclass(frozen=True)
class Settings:
    database_path: Path = Path("/tmp/backend.sqlite3")


@lru_cache
def get_settings() -> Settings:
    database_path = os.getenv("DATABASE_PATH", "/tmp/backend.sqlite3")
    return Settings(database_path=Path(database_path))
