import json
import logging
import time
from uuid import uuid4

from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse
from starlette.responses import Response

from app.core.auth import principal_from_token

logger = logging.getLogger("app.requests")


def install_middleware(app: FastAPI) -> None:
    @app.middleware("http")
    async def demo_auth_and_structured_request_logging(
        request: Request,
        call_next,
    ) -> Response:
        request_id = request.headers.get("x-request-id", str(uuid4()))
        start = time.perf_counter()
        status_code = 500

        try:
            auth_response = require_demo_token(request)
            if auth_response is not None:
                status_code = auth_response.status_code
                return auth_response

            response = await call_next(request)
            status_code = response.status_code
            return response
        finally:
            duration_ms = round((time.perf_counter() - start) * 1000, 3)
            logger.info(
                json.dumps(
                    {
                        "event": "http_request",
                        "request_id": request_id,
                        "method": request.method,
                        "path": request.url.path,
                        "status_code": status_code,
                        "duration_ms": duration_ms,
                    }
                )
            )


def require_demo_token(request: Request) -> Response | None:
    if not request.url.path.startswith("/v1/"):
        return None

    authorization = request.headers.get("authorization", "")
    if not authorization.lower().startswith("bearer "):
        return JSONResponse({"detail": "Missing bearer token"}, status_code=401)

    token = authorization[7:].strip()
    principal = principal_from_token(token)
    if principal is None:
        return JSONResponse({"detail": "Invalid bearer token"}, status_code=401)

    request.state.principal = principal
    if request.url.path.startswith("/v1/admin/") and principal.role != "admin":
        return JSONResponse(
            {"detail": "Token is not allowed to access admin endpoints"},
            status_code=403,
        )

    return None
