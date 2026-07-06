from fastapi import APIRouter, Request, Response, status

from app.core.config import get_settings
from app.db.session import check_database_ready
from app.generated.models import HealthResponse, ReadinessResponse

router = APIRouter(tags=["health"])


@router.get(
    "/healthz",
    response_model=HealthResponse,
    status_code=status.HTTP_200_OK,
)
async def healthz() -> HealthResponse:
    return HealthResponse(status="ok")


@router.get(
    "/readyz",
    response_model=ReadinessResponse,
    status_code=status.HTTP_200_OK,
)
async def readyz(request: Request, response: Response) -> ReadinessResponse:
    settings = getattr(request.app.state, "settings", get_settings())
    if check_database_ready(settings):
        return ReadinessResponse(status="ready")

    response.status_code = status.HTTP_503_SERVICE_UNAVAILABLE
    return ReadinessResponse(status="not_ready")
