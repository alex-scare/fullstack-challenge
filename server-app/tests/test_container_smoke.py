from __future__ import annotations

import shutil
import time
from pathlib import Path

import httpx
import pytest

ROOT = Path(__file__).resolve().parents[2]
DATA_DIR = ROOT / "data" / "default"
ADMIN_HEADERS = {"Authorization": "Bearer admin-token"}
STORE_HEADERS = {"Authorization": "Bearer store-token:store_a"}


def test_backend_container_ingests_defaults_and_serves_recommendations() -> None:
    if shutil.which("docker") is None:
        pytest.skip("Docker CLI is required for the backend container smoke test")

    docker_module = pytest.importorskip(
        "docker",
        reason="install requirements-dev.txt to run the backend container smoke test",
    )
    container_module = pytest.importorskip(
        "testcontainers.core.container",
        reason="install requirements-dev.txt to run the backend container smoke test",
    )
    image_module = pytest.importorskip(
        "testcontainers.core.image",
        reason="install requirements-dev.txt to run the backend container smoke test",
    )

    docker_container = container_module.DockerContainer
    docker_image = image_module.DockerImage

    try:
        docker_module.from_env().ping()
    except Exception as exc:
        pytest.skip(f"Docker daemon is required for the container smoke test: {exc}")

    with docker_image(
        path=str(ROOT / "server-app"),
        tag="challenge-backend:testcontainers",
    ) as image:
        with (
            docker_container(str(image))
            .with_env("DATABASE_PATH", "/tmp/backend.sqlite3")
            .with_exposed_ports(8000)
        ) as container:
            base_url = _container_base_url(container)
            with httpx.Client(base_url=base_url, timeout=10) as client:
                _wait_until_ready(client, container)

                first_ingestion = _ingest_defaults(client)
                first_recommendations = _list_recommendations(client)

                second_ingestion = _ingest_defaults(client)
                second_recommendations = _list_recommendations(client)

    assert first_ingestion.status_code == 200, first_ingestion.text
    assert second_ingestion.status_code == 200, second_ingestion.text
    assert first_recommendations.status_code == 200, first_recommendations.text
    assert second_recommendations.status_code == 200, second_recommendations.text

    first_items = first_recommendations.json()["items"]
    second_items = second_recommendations.json()["items"]
    assert first_items
    assert second_items == first_items
    assert len({row["item_number"] for row in second_items}) == len(second_items)


def _container_base_url(container) -> str:
    host = container.get_container_host_ip()
    port = container.get_exposed_port(8000)
    return f"http://{host}:{port}"


def _wait_until_ready(client: httpx.Client, container) -> None:
    deadline = time.monotonic() + 60
    last_error: Exception | None = None

    while time.monotonic() < deadline:
        try:
            response = client.get("/readyz")
            if response.status_code == 200:
                return
        except httpx.HTTPError as exc:
            last_error = exc
        time.sleep(0.5)

    pytest.fail(
        "backend container did not become ready within 60s\n"
        f"last_error={last_error!r}\n"
        f"logs={_container_logs(container)}"
    )


def _ingest_defaults(client: httpx.Client) -> httpx.Response:
    return client.post(
        "/v1/admin/ingestions/csv",
        headers=ADMIN_HEADERS,
        files={
            "items": (
                "items.csv",
                (DATA_DIR / "items.csv").read_bytes(),
                "text/csv",
            ),
            "orderable_items": (
                "orderable_items.csv",
                (DATA_DIR / "orderable_items.csv").read_bytes(),
                "text/csv",
            ),
            "inventory": (
                "inventory.csv",
                (DATA_DIR / "inventory.csv").read_bytes(),
                "text/csv",
            ),
            "order_recommendations": (
                "order_recommendations.csv",
                (DATA_DIR / "order_recommendations.csv").read_bytes(),
                "text/csv",
            ),
        },
    )


def _list_recommendations(client: httpx.Client) -> httpx.Response:
    return client.get(
        "/v1/stores/store_a/recommendations",
        headers=STORE_HEADERS,
        params={"ordering_day": "2024-01-01", "limit": 200},
    )


def _container_logs(container) -> str:
    try:
        logs = container.get_logs()
    except Exception as exc:
        return f"<could not read container logs: {exc!r}>"

    if isinstance(logs, tuple):
        return "\n".join(
            part.decode("utf-8", errors="replace")
            if isinstance(part, bytes)
            else str(part)
            for part in logs
        )
    if isinstance(logs, bytes):
        return logs.decode("utf-8", errors="replace")
    return str(logs)
