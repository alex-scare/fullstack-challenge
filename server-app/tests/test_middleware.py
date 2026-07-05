import json
import logging

from fastapi.testclient import TestClient

from app.core.config import get_settings
from app.main import create_app


def test_request_logging_is_structured(tmp_path, monkeypatch, caplog) -> None:
    monkeypatch.setenv("DATABASE_PATH", str(tmp_path / "app.sqlite3"))
    get_settings.cache_clear()

    with caplog.at_level(logging.INFO, logger="app.requests"):
        with TestClient(create_app()) as client:
            response = client.get("/healthz", headers={"x-request-id": "test-request"})

    assert response.status_code == 200

    request_logs = [
        json.loads(record.message)
        for record in caplog.records
        if record.name == "app.requests"
    ]
    assert request_logs == [
        {
            "event": "http_request",
            "request_id": "test-request",
            "method": "GET",
            "path": "/healthz",
            "status_code": 200,
            "duration_ms": request_logs[0]["duration_ms"],
        }
    ]

    get_settings.cache_clear()
