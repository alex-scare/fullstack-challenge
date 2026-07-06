import sqlite3

from fastapi.testclient import TestClient

from app.core.config import Settings, get_settings
from app.db.session import check_database_ready
from app.main import create_app


def test_health_and_readiness_endpoints(tmp_path, monkeypatch) -> None:
    monkeypatch.setenv("DATABASE_PATH", str(tmp_path / "app.sqlite3"))
    get_settings.cache_clear()

    with TestClient(create_app()) as client:
        health_response = client.get("/healthz")
        readiness_response = client.get("/readyz")

    assert health_response.status_code == 200
    assert health_response.json() == {"status": "ok"}
    assert readiness_response.status_code == 200
    assert readiness_response.json() == {"status": "ready"}

    get_settings.cache_clear()


def test_database_ready_requires_initialized_schema(tmp_path) -> None:
    database_path = tmp_path / "app.sqlite3"
    settings = Settings(database_path=database_path)

    assert check_database_ready(settings) is False
    assert not database_path.exists()

    with sqlite3.connect(database_path):
        pass

    assert check_database_ready(settings) is False
