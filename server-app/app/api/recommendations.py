from __future__ import annotations

from datetime import date
from typing import Annotated

from fastapi import APIRouter, Depends, HTTPException, Query, Request, status

from app.core.auth import Principal, can_access_store, normalize_store_id
from app.core.deps import get_principal
from app.generated.models import RecommendationPage
from app.services.recommendations import (
    DEFAULT_RECOMMENDATION_LIMIT,
    MAX_RECOMMENDATION_LIMIT,
    InvalidPageTokenError,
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
) -> RecommendationPage:
    normalized_store_id = normalize_store_id(store_id)
    if not can_access_store(principal, normalized_store_id):
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Store is not visible to the current principal",
        )

    parsed_ordering_day = _parse_query_date(ordering_day, "ordering_day")
    try:
        return list_recommendations(
            request.app.state.settings,
            store_id=normalized_store_id,
            ordering_day=parsed_ordering_day,
            limit=limit,
            page_token=page_token,
        )
    except InvalidPageTokenError as exc:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=str(exc),
        ) from exc


def _parse_query_date(value: str, field_name: str) -> date:
    try:
        return date.fromisoformat(value[:10])
    except ValueError as exc:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Invalid {field_name}",
        ) from exc
