from fastapi.testclient import TestClient

from app.core.config import get_settings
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
