from __future__ import annotations

from typing import Annotated

from fastapi import APIRouter, Depends, Request, status

from app.core.auth import Principal
from app.core.deps import get_principal
from app.generated.models import StoreListResponse
from app.services.stores import list_visible_stores

router = APIRouter(prefix="/v1", tags=["stores"])


@router.get(
    "/stores",
    response_model=StoreListResponse,
    status_code=status.HTTP_200_OK,
    operation_id="listStores",
)
async def list_stores(
    request: Request,
    principal: Annotated[Principal, Depends(get_principal)],
) -> StoreListResponse:
    return list_visible_stores(request.app.state.settings, principal)
