from __future__ import annotations

from datetime import date
from typing import Annotated

from fastapi import APIRouter, Depends, HTTPException, Query, Request, status

from app.core.auth import Principal, can_access_store, normalize_store_id
from app.core.deps import get_principal
from app.db.recommendations import RecommendationFilters
from app.generated.models import CategoryListResponse, RecommendationPage
from app.services.recommendations import (
    DEFAULT_RECOMMENDATION_LIMIT,
    MAX_RECOMMENDATION_LIMIT,
    InvalidPageTokenError,
    list_recommendation_categories,
    list_recommendations,
)

router = APIRouter(prefix="/v1/stores/{store_id}", tags=["recommendations"])


@router.get(
    "/recommendations",
    response_model=RecommendationPage,
    status_code=status.HTTP_200_OK,
    operation_id="listRecommendations",
)
async def list_store_recommendations(
    request: Request,
    store_id: str,
    ordering_day: Annotated[str, Query()],
    principal: Annotated[Principal, Depends(get_principal)],
    limit: Annotated[
        int,
        Query(ge=1, le=MAX_RECOMMENDATION_LIMIT),
    ] = DEFAULT_RECOMMENDATION_LIMIT,
    page_token: str | None = None,
    item_number: int | None = None,
    name: str | None = None,
    category: str | None = None,
    is_bio: bool | None = None,
    inventory_quantity_min: float | None = None,
    inventory_quantity_max: float | None = None,
    recommended_quantity_min: int | None = None,
    recommended_quantity_max: int | None = None,
    delivery_day: str | None = None,
) -> RecommendationPage:
    normalized_store_id = _normalize_accessible_store_id(store_id, principal)
    parsed_ordering_day = _parse_query_date(ordering_day, "ordering_day")
    parsed_delivery_day = (
        _parse_query_date(delivery_day, "delivery_day")
        if delivery_day is not None
        else None
    )
    _validate_range(
        inventory_quantity_min,
        inventory_quantity_max,
        "inventory_quantity",
    )
    _validate_range(
        recommended_quantity_min,
        recommended_quantity_max,
        "recommended_quantity",
    )
    filters = RecommendationFilters(
        item_number=item_number,
        name=_normalized_text_filter(name),
        category=_normalized_category_filter(category),
        is_bio=is_bio,
        inventory_quantity_min=inventory_quantity_min,
        inventory_quantity_max=inventory_quantity_max,
        recommended_quantity_min=recommended_quantity_min,
        recommended_quantity_max=recommended_quantity_max,
        delivery_day=parsed_delivery_day,
    )
    try:
        return list_recommendations(
            request.app.state.settings,
            store_id=normalized_store_id,
            ordering_day=parsed_ordering_day,
            limit=limit,
            page_token=page_token,
            filters=filters,
        )
    except InvalidPageTokenError as exc:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=str(exc),
        ) from exc


@router.get(
    "/recommendation-categories",
    response_model=CategoryListResponse,
    status_code=status.HTTP_200_OK,
    operation_id="listRecommendationCategories",
)
async def list_store_recommendation_categories(
    request: Request,
    store_id: str,
    ordering_day: Annotated[str, Query()],
    principal: Annotated[Principal, Depends(get_principal)],
) -> CategoryListResponse:
    normalized_store_id = _normalize_accessible_store_id(store_id, principal)
    parsed_ordering_day = _parse_query_date(ordering_day, "ordering_day")

    return list_recommendation_categories(
        request.app.state.settings,
        store_id=normalized_store_id,
        ordering_day=parsed_ordering_day,
    )


def _normalize_accessible_store_id(store_id: str, principal: Principal) -> str:
    normalized_store_id = normalize_store_id(store_id)
    if not can_access_store(principal, normalized_store_id):
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Store is not visible to the current principal",
        )
    return normalized_store_id


def _parse_query_date(value: str, field_name: str) -> date:
    try:
        return date.fromisoformat(value[:10])
    except ValueError as exc:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Invalid {field_name}",
        ) from exc


def _normalized_text_filter(value: str | None) -> str | None:
    if value is None:
        return None

    normalized = value.strip()
    return normalized or None


def _normalized_category_filter(value: str | None) -> str | None:
    normalized = _normalized_text_filter(value)
    if normalized is None:
        return None
    return normalized.lower()


def _validate_range(
    minimum: float | int | None,
    maximum: float | int | None,
    field_name: str,
) -> None:
    if minimum is not None and maximum is not None and minimum > maximum:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Invalid {field_name} range",
        )
