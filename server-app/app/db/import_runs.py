from __future__ import annotations

import hashlib
import sqlite3
from typing import Any

from app.ingestion.models import EntityBatch


def save_import_run(
    connection: sqlite3.Connection,
    batch: EntityBatch[Any],
) -> None:
    upload = batch.upload
    connection.execute(
        """
        INSERT INTO ingestion_runs (
            source_filename,
            source_size_bytes,
            source_checksum,
            entity,
            processed_rows,
            failed_rows,
            duplicate_rows,
            warning_rows
        )
        VALUES (?, ?, ?, ?, ?, ?, ?, ?)
        """,
        (
            upload.filename,
            len(upload.content),
            hashlib.sha256(upload.content).hexdigest(),
            batch.entity,
            batch.processed_rows,
            batch.failed_rows,
            batch.duplicate_rows,
            batch.warning_rows,
        ),
    )
