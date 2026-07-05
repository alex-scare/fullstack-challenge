from fastapi.testclient import TestClient

from app.core.config import get_settings
from app.main import create_app

INGESTION_URL = "/v1/admin/ingestions/csv"
ADMIN_HEADERS = {"Authorization": "Bearer admin-token"}
STORE_A_HEADERS = {"Authorization": "Bearer store-token:store_a"}
STORE_B_HEADERS = {"Authorization": "Bearer store-token:store_b"}


def test_recommendations_return_joined_first_page_and_require_ordering_day(
    tmp_path,
    monkeypatch,
) -> None:
    monkeypatch.setenv("DATABASE_PATH", str(tmp_path / "app.sqlite3"))
    get_settings.cache_clear()

    with TestClient(create_app()) as client:
        ingest_response = _ingest_recommendation_fixture(client)
        response = client.get(
            "/v1/stores/store_a/recommendations",
            headers=STORE_A_HEADERS,
            params={"ordering_day": "2024-01-01T00:00:00.000Z", "limit": 2},
        )
        missing_date_response = client.get(
            "/v1/stores/store_a/recommendations",
            headers=STORE_A_HEADERS,
        )

    assert ingest_response.status_code == 200
    assert response.status_code == 200
    assert response.json() == {
        "items": [
            {
                "item_number": 1001,
                "name": "Apple",
                "category": "Fruits",
                "is_bio": False,
                "inventory_quantity": 4.0,
                "recommended_quantity": 3,
                "delivery_day": "2024-01-02",
            },
            {
                "item_number": 1002,
                "name": "Carrot",
                "category": "Vegetables",
                "is_bio": True,
                "inventory_quantity": 8.0,
                "recommended_quantity": 5,
                "delivery_day": "2024-01-02",
            },
        ],
        "next_page_token": response.json()["next_page_token"],
    }
    assert response.json()["next_page_token"] is not None
    assert missing_date_response.status_code == 422

    get_settings.cache_clear()


def test_recommendations_use_stable_page_tokens(tmp_path, monkeypatch) -> None:
    monkeypatch.setenv("DATABASE_PATH", str(tmp_path / "app.sqlite3"))
    get_settings.cache_clear()

    with TestClient(create_app()) as client:
        _ingest_recommendation_fixture(client)
        first_response = client.get(
            "/v1/stores/store_a/recommendations",
            headers=STORE_A_HEADERS,
            params={"ordering_day": "2024-01-01", "limit": 2},
        )
        next_page_token = first_response.json()["next_page_token"]
        second_response = client.get(
            "/v1/stores/store_a/recommendations",
            headers=STORE_A_HEADERS,
            params={
                "ordering_day": "2024-01-01",
                "limit": 2,
                "page_token": next_page_token,
            },
        )
        invalid_token_response = client.get(
            "/v1/stores/store_a/recommendations",
            headers=STORE_A_HEADERS,
            params={"ordering_day": "2024-01-01", "page_token": "not-a-token"},
        )
        mismatched_token_response = client.get(
            "/v1/stores/store_b/recommendations",
            headers=ADMIN_HEADERS,
            params={
                "ordering_day": "2024-01-01",
                "page_token": next_page_token,
            },
        )

    assert first_response.status_code == 200
    assert [row["item_number"] for row in first_response.json()["items"]] == [
        1001,
        1002,
    ]
    assert second_response.status_code == 200
    assert second_response.json() == {
        "items": [
            {
                "item_number": 1003,
                "name": "Milk",
                "category": "Dairy",
                "is_bio": False,
                "inventory_quantity": 2.0,
                "recommended_quantity": 1,
                "delivery_day": "2024-01-03",
            }
        ],
        "next_page_token": None,
    }
    assert invalid_token_response.status_code == 400
    assert invalid_token_response.json() == {"detail": "Invalid page token"}
    assert mismatched_token_response.status_code == 400
    assert mismatched_token_response.json() == {
        "detail": "Page token does not match this request"
    }

    get_settings.cache_clear()


def test_store_scoped_token_cannot_read_another_store(tmp_path, monkeypatch) -> None:
    monkeypatch.setenv("DATABASE_PATH", str(tmp_path / "app.sqlite3"))
    get_settings.cache_clear()

    with TestClient(create_app()) as client:
        _ingest_recommendation_fixture(client)
        denied_response = client.get(
            "/v1/stores/store_a/recommendations",
            headers=STORE_B_HEADERS,
            params={"ordering_day": "2024-01-01"},
        )
        allowed_response = client.get(
            "/v1/stores/store_a/recommendations",
            headers=STORE_A_HEADERS,
            params={"ordering_day": "2024-01-01", "limit": 10},
        )
        too_large_limit_response = client.get(
            "/v1/stores/store_a/recommendations",
            headers=STORE_A_HEADERS,
            params={"ordering_day": "2024-01-01", "limit": 201},
        )

    assert denied_response.status_code == 403
    assert denied_response.json() == {
        "detail": "Store is not visible to the current principal"
    }
    assert allowed_response.status_code == 200
    assert len(allowed_response.json()["items"]) == 3
    assert allowed_response.json()["next_page_token"] is None
    assert too_large_limit_response.status_code == 422

    get_settings.cache_clear()


def _ingest_recommendation_fixture(client: TestClient):
    return client.post(
        INGESTION_URL,
        headers=ADMIN_HEADERS,
        files={
            "items": (
                "items.csv",
                _csv(
                    "item_number,name,category,is_bio,purchase_price,suggested_retail_price",
                    "1001,Apple,Fruits,False,1.0,1.5",
                    "1002,Carrot,Vegetables,True,1.0,1.5",
                    "1003,Milk,Dairy,False,1.0,1.5",
                ),
                "text/csv",
            ),
            "orderable_items": (
                "orderable_items.csv",
                _csv(
                    "store_id,item_number,ordering_day,delivery_day,purchase_price,suggested_retail_price,profit_margin,tags,category",
                    "store_a,1001,2024-01-01,2024-01-02,1.0,1.5,0.5,,Fruits",
                    "store_a,1002,2024-01-01,2024-01-02,1.0,1.5,0.5,,Vegetables",
                    "store_a,1003,2024-01-01,2024-01-03,1.0,1.5,0.5,,Dairy",
                    "store_b,1001,2024-01-01,2024-01-02,1.0,1.5,0.5,,Fruits",
                ),
                "text/csv",
            ),
            "inventory": (
                "inventory.csv",
                _csv(
                    "store_id,item_number,day,quantity",
                    "store_a,1001,2024-01-01,4.0",
                    "store_a,1002,2024-01-01,8.0",
                    "store_a,1003,2024-01-01,2.0",
                    "store_b,1001,2024-01-01,7.0",
                ),
                "text/csv",
            ),
            "order_recommendations": (
                "order_recommendations.csv",
                _csv(
                    "store_id,item_number,ordering_day,delivery_day,recommended_quantity",
                    "store_a,1002,2024-01-01,2024-01-02,5",
                    "store_a,1001,2024-01-01,2024-01-02,3",
                    "store_a,1003,2024-01-01,2024-01-03,1",
                    "store_b,1001,2024-01-01,2024-01-02,2",
                ),
                "text/csv",
            ),
        },
    )


def _csv(header: str, *rows: str) -> bytes:
    return ("\n".join((header, *rows)) + "\n").encode("utf-8")
