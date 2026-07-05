from __future__ import annotations

import base64
import json
import sqlite3
from dataclasses import dataclass
from datetime import date

from app.core.config import Settings
from app.db.recommendations import (
    RecommendationFilters,
    RecommendationRecord,
    list_recommendation_categories as list_db_recommendation_categories,
    list_recommendation_records,
)
from app.generated.models import (
    CategoryListResponse,
    CategoryOption,
    RecommendationPage,
    RecommendationRow,
)

DEFAULT_RECOMMENDATION_LIMIT = 50
MAX_RECOMMENDATION_LIMIT = 200


class InvalidPageTokenError(ValueError):
    pass


@dataclass(frozen=True)
class PageCursor:
    store_id: str
    ordering_day: date
    last_item_number: int
    filters: dict[str, object]


def list_recommendations(
    settings: Settings,
    store_id: str,
    ordering_day: date,
    limit: int = DEFAULT_RECOMMENDATION_LIMIT,
    page_token: str | None = None,
    filters: RecommendationFilters | None = None,
) -> RecommendationPage:
    filters = filters or RecommendationFilters()
    cursor = _decode_page_token(page_token, store_id, ordering_day, filters)
    last_item_number = cursor.last_item_number if cursor is not None else None

    with sqlite3.connect(settings.database_path) as connection:
        records = list_recommendation_records(
            connection=connection,
            store_id=store_id,
            ordering_day=ordering_day.isoformat(),
            limit=limit + 1,
            after_item_number=last_item_number,
            filters=filters,
        )

    visible_records = records[:limit]
    next_page_token = None
    if len(records) > limit and visible_records:
        next_page_token = _encode_page_token(
            PageCursor(
                store_id=store_id,
                ordering_day=ordering_day,
                last_item_number=visible_records[-1].item_number,
                filters=filters.token_payload(),
            )
        )

    return RecommendationPage(
        items=[_to_response_row(record) for record in visible_records],
        next_page_token=next_page_token,
    )


def list_recommendation_categories(
    settings: Settings,
    store_id: str,
    ordering_day: date,
) -> CategoryListResponse:
    with sqlite3.connect(settings.database_path) as connection:
        categories = list_db_recommendation_categories(
            connection,
            store_id=store_id,
            ordering_day=ordering_day.isoformat(),
        )

    return CategoryListResponse(
        categories=[CategoryOption(category=category) for category in categories],
    )


def _to_response_row(record: RecommendationRecord) -> RecommendationRow:
    return RecommendationRow(
        item_number=record.item_number,
        name=record.name,
        category=record.category,
        is_bio=record.is_bio,
        inventory_quantity=record.inventory_quantity,
        recommended_quantity=record.recommended_quantity,
        delivery_day=date.fromisoformat(record.delivery_day),
    )


def _encode_page_token(cursor: PageCursor) -> str:
    payload = {
        "v": 1,
        "store_id": cursor.store_id,
        "ordering_day": cursor.ordering_day.isoformat(),
        "last_item_number": cursor.last_item_number,
        "filters": cursor.filters,
    }
    encoded = base64.urlsafe_b64encode(
        json.dumps(payload, separators=(",", ":"), sort_keys=True).encode("utf-8")
    ).decode("ascii")
    return encoded.rstrip("=")


def _decode_page_token(
    token: str | None,
    store_id: str,
    ordering_day: date,
    filters: RecommendationFilters,
) -> PageCursor | None:
    if token is None:
        return None

    try:
        padded_token = token + "=" * (-len(token) % 4)
        payload = json.loads(base64.urlsafe_b64decode(padded_token).decode("utf-8"))
        if not isinstance(payload, dict):
            raise ValueError("page token payload must be an object")
        if payload.get("v") != 1:
            raise ValueError("unsupported page token version")
        cursor = PageCursor(
            store_id=str(payload["store_id"]),
            ordering_day=date.fromisoformat(str(payload["ordering_day"])),
            last_item_number=int(payload["last_item_number"]),
            filters=dict(payload.get("filters", {})),
        )
    except (KeyError, TypeError, ValueError) as exc:
        raise InvalidPageTokenError("Invalid page token") from exc

    if (
        cursor.store_id != store_id
        or cursor.ordering_day != ordering_day
        or cursor.filters != filters.token_payload()
    ):
        raise InvalidPageTokenError("Page token does not match this request")

    return cursor
