import json
import logging
import time
from uuid import uuid4

from fastapi import FastAPI, Request
from starlette.responses import Response

logger = logging.getLogger("app.requests")


def install_middleware(app: FastAPI) -> None:
    @app.middleware("http")
    async def structured_request_logging(
        request: Request,
        call_next,
    ) -> Response:
        request_id = request.headers.get("x-request-id", str(uuid4()))
        start = time.perf_counter()
        status_code = 500

        try:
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
