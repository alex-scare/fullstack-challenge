from __future__ import annotations

import sqlite3

from app.core.auth import Principal
from app.core.config import Settings
from app.db import stores
from app.generated.models import Store, StoreListResponse


def list_visible_stores(
    settings: Settings,
    principal: Principal,
) -> StoreListResponse:
    with sqlite3.connect(settings.database_path) as connection:
        store_ids = stores.list_store_ids(connection)

    if principal.role == "store":
        allowed_store_ids = set(principal.store_ids)
        store_ids = [
            store_id for store_id in store_ids if store_id in allowed_store_ids
        ]

    return StoreListResponse(
        stores=[Store(store_id=store_id) for store_id in store_ids],
    )
