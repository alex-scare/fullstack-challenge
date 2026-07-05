from fastapi import APIRouter, Request, status
from fastapi.responses import JSONResponse

from app.core.config import get_settings
from app.db.session import check_database_ready

router = APIRouter(tags=["health"])


@router.get("/healthz", status_code=status.HTTP_200_OK)
async def healthz() -> dict[str, str]:
    return {"status": "ok"}


@router.get("/readyz", status_code=status.HTTP_200_OK)
async def readyz(request: Request) -> JSONResponse:
    settings = getattr(request.app.state, "settings", get_settings())
    if check_database_ready(settings):
        return JSONResponse({"status": "ready"})

    return JSONResponse(
        {"status": "not_ready"},
        status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
    )
