from collections.abc import AsyncGenerator
from contextlib import asynccontextmanager

from fastapi import FastAPI

from app.api.health import router as health_router
from app.api.ingestion import router as ingestion_router
from app.api.recommendations import router as recommendations_router
from app.api.stores import router as stores_router
from app.core.config import get_settings
from app.core.exceptions import install_exception_handlers
from app.core.logging import configure_logging
from app.core.middleware import install_middleware
from app.db.session import initialize_database


@asynccontextmanager
async def lifespan(app: FastAPI) -> AsyncGenerator[None]:
    settings = get_settings()
    initialize_database(settings)
    app.state.settings = settings
    yield


def create_app() -> FastAPI:
    configure_logging()

    app = FastAPI(
        title="Challenge API",
        version="0.1.0",
        lifespan=lifespan,
    )

    install_middleware(app)
    install_exception_handlers(app)
    app.include_router(health_router)
    app.include_router(ingestion_router)
    app.include_router(recommendations_router)
    app.include_router(stores_router)

    return app


app = create_app()
