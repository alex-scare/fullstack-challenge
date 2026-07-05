from __future__ import annotations

from dataclasses import dataclass
from typing import Literal

Role = Literal["admin", "store"]

ADMIN_TOKEN = "admin-token"
STORE_TOKEN_PREFIX = "store-token:"


@dataclass(frozen=True)
class Principal:
    role: Role
    store_ids: tuple[str, ...] = ()


def principal_from_token(token: str) -> Principal | None:
    if token == ADMIN_TOKEN:
        return Principal(role="admin")

    if token.startswith(STORE_TOKEN_PREFIX):
        store_id = token.removeprefix(STORE_TOKEN_PREFIX).strip().lower()
        if store_id:
            return Principal(role="store", store_ids=(store_id,))

    return None
