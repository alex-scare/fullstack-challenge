import json
import logging
import sqlite3
from pathlib import Path

from fastapi.testclient import TestClient

from app.core.config import get_settings
from app.main import create_app

ROOT = Path(__file__).resolve().parents[2]
DATA_DIR = ROOT / "data" / "default"
INGESTION_URL = "/v1/admin/ingestions/csv"
ADMIN_HEADERS = {"Authorization": "Bearer admin-token"}
STORE_HEADERS = {"Authorization": "Bearer store-token:store_a"}


def test_ingestion_requires_admin_token(tmp_path, monkeypatch) -> None:
    monkeypatch.setenv("DATABASE_PATH", str(tmp_path / "app.sqlite3"))
    get_settings.cache_clear()

    with TestClient(create_app()) as client:
        missing_response = client.post(INGESTION_URL)
        store_response = client.post(INGESTION_URL, headers=STORE_HEADERS)

    assert missing_response.status_code == 401
    assert missing_response.json() == {"detail": "Missing bearer token"}
    assert store_response.status_code == 403
    assert store_response.json() == {
        "detail": "Token is not allowed to access admin endpoints",
    }

    get_settings.cache_clear()


def test_admin_can_ingest_default_csv_files(tmp_path, monkeypatch) -> None:
    database_path = tmp_path / "app.sqlite3"
    monkeypatch.setenv("DATABASE_PATH", str(database_path))
    get_settings.cache_clear()

    with TestClient(create_app()) as client:
        response = client.post(
            INGESTION_URL,
            headers=ADMIN_HEADERS,
            files=_default_csv_files(),
        )

    assert response.status_code == 200
    entities = {entity["entity"]: entity for entity in response.json()["entities"]}
    assert set(entities) == {
        "items",
        "orderable_items",
        "inventory",
        "order_recommendations",
    }
    assert entities["items"] == {
        "entity": "items",
        "processed_rows": 50,
        "failed_rows": 0,
        "duplicate_rows": 0,
        "warning_rows": 0,
    }
    assert entities["orderable_items"] == {
        "entity": "orderable_items",
        "processed_rows": 24394,
        "failed_rows": 610,
        "duplicate_rows": 196,
        "warning_rows": 806,
    }
    assert entities["inventory"] == {
        "entity": "inventory",
        "processed_rows": 24335,
        "failed_rows": 1419,
        "duplicate_rows": 114,
        "warning_rows": 1533,
    }
    assert entities["order_recommendations"] == {
        "entity": "order_recommendations",
        "processed_rows": 24394,
        "failed_rows": 941,
        "duplicate_rows": 292,
        "warning_rows": 1233,
    }

    with sqlite3.connect(database_path) as connection:
        assert _table_count(connection, "items") == entities["items"]["processed_rows"]
        assert _table_count(connection, "stores") > 0
        assert (
            _table_count(connection, "orderable_items")
            == entities["orderable_items"]["processed_rows"]
        )
        assert (
            _table_count(connection, "inventory")
            == entities["inventory"]["processed_rows"]
        )
        assert (
            _table_count(connection, "order_recommendations")
            == entities["order_recommendations"]["processed_rows"]
        )
        assert _table_count(connection, "ingestion_runs") == 4

    get_settings.cache_clear()


def test_admin_can_ingest_only_items_file(tmp_path, monkeypatch) -> None:
    database_path = tmp_path / "app.sqlite3"
    monkeypatch.setenv("DATABASE_PATH", str(database_path))
    get_settings.cache_clear()

    with TestClient(create_app()) as client:
        response = client.post(
            INGESTION_URL,
            headers=ADMIN_HEADERS,
            files={
                "items": (
                    "items.csv",
                    (DATA_DIR / "items.csv").read_bytes(),
                    "text/csv",
                )
            },
        )

    assert response.status_code == 200
    assert response.json()["entities"] == [
        {
            "entity": "items",
            "processed_rows": 50,
            "failed_rows": 0,
            "duplicate_rows": 0,
            "warning_rows": 0,
        }
    ]

    with sqlite3.connect(database_path) as connection:
        assert _table_count(connection, "items") == 50
        assert _table_count(connection, "ingestion_runs") == 1

    get_settings.cache_clear()


def test_admin_upload_requires_at_least_one_file(tmp_path, monkeypatch) -> None:
    monkeypatch.setenv("DATABASE_PATH", str(tmp_path / "app.sqlite3"))
    get_settings.cache_clear()

    with TestClient(create_app()) as client:
        response = client.post(INGESTION_URL, headers=ADMIN_HEADERS)

    assert response.status_code == 400
    assert response.json() == {"detail": "At least one recognized CSV file is required"}

    get_settings.cache_clear()


def test_admin_upload_rejects_unknown_file_fields(tmp_path, monkeypatch) -> None:
    monkeypatch.setenv("DATABASE_PATH", str(tmp_path / "app.sqlite3"))
    get_settings.cache_clear()

    with TestClient(create_app()) as client:
        response = client.post(
            INGESTION_URL,
            headers=ADMIN_HEADERS,
            files={
                "items": (
                    "items.csv",
                    (DATA_DIR / "items.csv").read_bytes(),
                    "text/csv",
                ),
                "unknown": ("unknown.csv", b"unexpected\n", "text/csv"),
            },
        )

    assert response.status_code == 400
    assert response.json() == {"detail": "Unknown CSV file fields: unknown"}

    get_settings.cache_clear()


def test_admin_can_ingest_operational_files_after_item_refs_exist(
    tmp_path,
    monkeypatch,
) -> None:
    database_path = tmp_path / "app.sqlite3"
    monkeypatch.setenv("DATABASE_PATH", str(database_path))
    get_settings.cache_clear()

    with TestClient(create_app()) as client:
        items_response = client.post(
            INGESTION_URL,
            headers=ADMIN_HEADERS,
            files={
                "items": (
                    "items.csv",
                    _csv(
                        "item_number,name,category,is_bio,purchase_price,suggested_retail_price",
                        "1001,Apple, Fruits ,False,1.0,1.5",
                    ),
                    "text/csv",
                )
            },
        )
        operational_response = client.post(
            INGESTION_URL,
            headers=ADMIN_HEADERS,
            files={
                "orderable_items": (
                    "orderable_items.csv",
                    _csv(
                        "store_id,item_number,ordering_day,delivery_day,purchase_price,suggested_retail_price,profit_margin,tags,category",
                        " Store_A ,1001,2024-01-01,2024-01-02,1.0,1.5,0.5,, FRUITS ",
                    ),
                    "text/csv",
                ),
                "inventory": (
                    "inventory.csv",
                    _csv(
                        "store_id,item_number,day,quantity",
                        " Store_A ,1001,2024-01-01,4.0",
                    ),
                    "text/csv",
                ),
                "order_recommendations": (
                    "order_recommendations.csv",
                    _csv(
                        "store_id,item_number,ordering_day,delivery_day,recommended_quantity",
                        " Store_A ,1001,2024-01-01,2024-01-02,3",
                    ),
                    "text/csv",
                ),
            },
        )

    assert items_response.status_code == 200
    assert operational_response.status_code == 200
    assert {
        entity["entity"]: entity["processed_rows"]
        for entity in operational_response.json()["entities"]
    } == {
        "orderable_items": 1,
        "inventory": 1,
        "order_recommendations": 1,
    }

    with sqlite3.connect(database_path) as connection:
        assert _table_count(connection, "items") == 1
        assert _table_count(connection, "orderable_items") == 1
        assert _table_count(connection, "inventory") == 1
        assert _table_count(connection, "order_recommendations") == 1
        assert connection.execute("SELECT store_id FROM stores").fetchall() == [
            ("store_a",)
        ]
        assert connection.execute("SELECT category FROM items").fetchone() == (
            "fruits",
        )
        assert connection.execute(
            "SELECT category FROM orderable_items"
        ).fetchone() == ("fruits",)

    get_settings.cache_clear()


def test_ingestion_counts_skipped_and_duplicate_rows_without_returning_details(
    tmp_path,
    monkeypatch,
    caplog,
) -> None:
    database_path = tmp_path / "app.sqlite3"
    monkeypatch.setenv("DATABASE_PATH", str(database_path))
    get_settings.cache_clear()

    with caplog.at_level(logging.WARNING, logger="app.ingestion"):
        with TestClient(create_app()) as client:
            response = client.post(
                INGESTION_URL,
                headers=ADMIN_HEADERS,
                files={
                    "items": (
                        "items.csv",
                        _csv(
                            "item_number,name,category,is_bio,purchase_price,suggested_retail_price",
                            "1001,Apple,Fruits,False,1.0,1.5",
                            "1002,,Fruits,False,1.0,1.5",
                            "1003,Banana,Fruits,maybe,1.0,1.5",
                        ),
                        "text/csv",
                    ),
                    "orderable_items": (
                        "orderable_items.csv",
                        _csv(
                            "store_id,item_number,ordering_day,delivery_day,purchase_price,suggested_retail_price,profit_margin,tags,category",
                            "store_a,1001,2024-01-01,2024-01-02,1.0,1.5,0.5,,Fruits",
                            "store_a,1001,bad-date,2024-01-02,1.0,1.5,0.5,,Fruits",
                            "store_a,9999,2024-01-01,2024-01-02,1.0,1.5,0.5,,Fruits",
                        ),
                        "text/csv",
                    ),
                    "inventory": (
                        "inventory.csv",
                        _csv(
                            "store_id,item_number,day,quantity",
                            "store_a,1001,2024-01-01,4.0",
                            "store_a,1001,2024-01-01,6.0",
                            "store_a,bad,2024-01-01,1.0",
                            "store_a,9999,2024-01-01,1.0",
                            "store_a,1001,bad-date,1.0",
                            "store_a,1001,2024-01-02,bad-number",
                        ),
                        "text/csv",
                    ),
                    "order_recommendations": (
                        "order_recommendations.csv",
                        _csv(
                            "store_id,item_number,ordering_day,delivery_day,recommended_quantity",
                            "store_a,1001.0,2024-01-01,2024-01-02,3",
                            "store_a,1001.0,2024-01-03,2024-01-04,1.5",
                        ),
                        "text/csv",
                    ),
                },
            )

    assert response.status_code == 200
    response_text = json.dumps(response.json())
    assert "row_number" not in response_text
    assert "missing item reference" not in response_text

    entities = {entity["entity"]: entity for entity in response.json()["entities"]}
    assert entities["items"] == {
        "entity": "items",
        "processed_rows": 1,
        "failed_rows": 2,
        "duplicate_rows": 0,
        "warning_rows": 2,
    }
    assert entities["orderable_items"] == {
        "entity": "orderable_items",
        "processed_rows": 1,
        "failed_rows": 2,
        "duplicate_rows": 0,
        "warning_rows": 2,
    }
    assert entities["inventory"] == {
        "entity": "inventory",
        "processed_rows": 1,
        "failed_rows": 4,
        "duplicate_rows": 1,
        "warning_rows": 5,
    }
    assert entities["order_recommendations"] == {
        "entity": "order_recommendations",
        "processed_rows": 1,
        "failed_rows": 1,
        "duplicate_rows": 0,
        "warning_rows": 1,
    }

    warning_logs = [
        json.loads(record.message)
        for record in caplog.records
        if record.name == "app.ingestion"
    ]
    assert [
        log["row_number"] for log in warning_logs if log["entity"] == "inventory"
    ] == [
        3,
        4,
        5,
        6,
        7,
    ]

    with sqlite3.connect(database_path) as connection:
        quantity = connection.execute("SELECT quantity FROM inventory").fetchone()
        assert quantity == (6.0,)

    get_settings.cache_clear()


def test_reingesting_same_files_does_not_duplicate_entity_rows(
    tmp_path, monkeypatch
) -> None:
    database_path = tmp_path / "app.sqlite3"
    monkeypatch.setenv("DATABASE_PATH", str(database_path))
    get_settings.cache_clear()

    with TestClient(create_app()) as client:
        first_response = client.post(
            INGESTION_URL,
            headers=ADMIN_HEADERS,
            files=_default_csv_files(),
        )
        with sqlite3.connect(database_path) as connection:
            first_counts = _entity_table_counts(connection)

        second_response = client.post(
            INGESTION_URL,
            headers=ADMIN_HEADERS,
            files=_default_csv_files(),
        )
        with sqlite3.connect(database_path) as connection:
            second_counts = _entity_table_counts(connection)
            ingestion_runs_count = _table_count(connection, "ingestion_runs")

    assert first_response.status_code == 200
    assert second_response.status_code == 200
    assert second_counts == first_counts
    assert ingestion_runs_count == 8

    get_settings.cache_clear()


def _default_csv_files() -> dict[str, tuple[str, bytes, str]]:
    return {
        "items": (
            (DATA_DIR / "items.csv").name,
            (DATA_DIR / "items.csv").read_bytes(),
            "text/csv",
        ),
        "orderable_items": (
            (DATA_DIR / "orderable_items.csv").name,
            (DATA_DIR / "orderable_items.csv").read_bytes(),
            "text/csv",
        ),
        "inventory": (
            (DATA_DIR / "inventory.csv").name,
            (DATA_DIR / "inventory.csv").read_bytes(),
            "text/csv",
        ),
        "order_recommendations": (
            (DATA_DIR / "order_recommendations.csv").name,
            (DATA_DIR / "order_recommendations.csv").read_bytes(),
            "text/csv",
        ),
    }


def _csv(header: str, *rows: str) -> bytes:
    return ("\n".join((header, *rows)) + "\n").encode("utf-8")


def _table_count(connection: sqlite3.Connection, table_name: str) -> int:
    return connection.execute(f"SELECT COUNT(*) FROM {table_name}").fetchone()[0]


def _entity_table_counts(connection: sqlite3.Connection) -> dict[str, int]:
    return {
        table_name: _table_count(connection, table_name)
        for table_name in (
            "items",
            "orderable_items",
            "inventory",
            "order_recommendations",
        )
    }
