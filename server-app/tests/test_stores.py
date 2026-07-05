import sqlite3

from fastapi.testclient import TestClient

from app.core.config import get_settings
from app.main import create_app

INGESTION_URL = "/v1/admin/ingestions/csv"
STORES_URL = "/v1/stores"
ADMIN_HEADERS = {"Authorization": "Bearer admin-token"}


def test_stores_are_empty_before_ingestion_and_require_token(
    tmp_path, monkeypatch
) -> None:
    monkeypatch.setenv("DATABASE_PATH", str(tmp_path / "app.sqlite3"))
    get_settings.cache_clear()

    with TestClient(create_app()) as client:
        missing_response = client.get(STORES_URL)
        invalid_response = client.get(
            STORES_URL,
            headers={"Authorization": "Bearer wrong-token"},
        )
        admin_response = client.get(STORES_URL, headers=ADMIN_HEADERS)

    assert missing_response.status_code == 401
    assert missing_response.json() == {"detail": "Missing bearer token"}
    assert invalid_response.status_code == 401
    assert invalid_response.json() == {"detail": "Invalid bearer token"}
    assert admin_response.status_code == 200
    assert admin_response.json() == {"stores": []}

    get_settings.cache_clear()


def test_stores_are_discovered_and_scoped_from_ingested_data(
    tmp_path,
    monkeypatch,
) -> None:
    database_path = tmp_path / "app.sqlite3"
    monkeypatch.setenv("DATABASE_PATH", str(database_path))
    get_settings.cache_clear()

    with TestClient(create_app()) as client:
        ingest_response = client.post(
            INGESTION_URL,
            headers=ADMIN_HEADERS,
            files={
                "items": (
                    "items.csv",
                    _csv(
                        "item_number,name,category,is_bio,purchase_price,suggested_retail_price",
                        "1001,Apple,Fruits,False,1.0,1.5",
                    ),
                    "text/csv",
                ),
                "inventory": (
                    "inventory.csv",
                    _csv(
                        "store_id,item_number,day,quantity",
                        " Store_A ,1001,2024-01-01,4.0",
                        "store_b,1001,2024-01-01,5.0",
                    ),
                    "text/csv",
                ),
            },
        )
        admin_response = client.get(STORES_URL, headers=ADMIN_HEADERS)
        store_a_response = client.get(
            STORES_URL,
            headers={"Authorization": "Bearer store-token:STORE_A"},
        )

        new_store_response = client.post(
            INGESTION_URL,
            headers=ADMIN_HEADERS,
            files={
                "inventory": (
                    "inventory.csv",
                    _csv(
                        "store_id,item_number,day,quantity",
                        "store_z,1001,2024-01-01,8.0",
                    ),
                    "text/csv",
                ),
            },
        )
        admin_after_new_store_response = client.get(STORES_URL, headers=ADMIN_HEADERS)

    assert ingest_response.status_code == 200
    assert new_store_response.status_code == 200
    assert admin_response.status_code == 200
    assert admin_response.json() == {
        "stores": [{"store_id": "store_a"}, {"store_id": "store_b"}]
    }
    assert store_a_response.status_code == 200
    assert store_a_response.json() == {"stores": [{"store_id": "store_a"}]}
    assert admin_after_new_store_response.status_code == 200
    assert admin_after_new_store_response.json() == {
        "stores": [
            {"store_id": "store_a"},
            {"store_id": "store_b"},
            {"store_id": "store_z"},
        ]
    }

    with sqlite3.connect(database_path) as connection:
        assert connection.execute("SELECT COUNT(*) FROM inventory").fetchone() == (3,)

    get_settings.cache_clear()


def _csv(header: str, *rows: str) -> bytes:
    return ("\n".join((header, *rows)) + "\n").encode("utf-8")
