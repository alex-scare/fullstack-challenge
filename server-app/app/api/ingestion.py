from typing import Annotated

from fastapi import APIRouter, File, HTTPException, Request, UploadFile, status

from app.generated.models import IngestionResponse
from app.ingestion.models import CsvUpload, IngestionInputError
from app.services.ingestion import ingest_csv_files

router = APIRouter(prefix="/v1/admin", tags=["admin"])

KNOWN_UPLOAD_FIELDS = {
    "items",
    "orderable_items",
    "inventory",
    "order_recommendations",
}


@router.post(
    "/ingestions/csv",
    response_model=IngestionResponse,
    status_code=status.HTTP_200_OK,
    operation_id="ingestCsv",
)
async def ingest_csv(
    request: Request,
    items: Annotated[UploadFile | None, File()] = None,
    orderable_items: Annotated[UploadFile | None, File()] = None,
    inventory: Annotated[UploadFile | None, File()] = None,
    order_recommendations: Annotated[UploadFile | None, File()] = None,
) -> IngestionResponse:
    form = await request.form()
    unknown_fields = sorted(set(form.keys()) - KNOWN_UPLOAD_FIELDS)
    if unknown_fields:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Unknown CSV file fields: {', '.join(unknown_fields)}",
        )

    uploads: dict[str, CsvUpload] = {}
    for entity, upload, default_filename in (
        ("items", items, "items.csv"),
        ("orderable_items", orderable_items, "orderable_items.csv"),
        ("inventory", inventory, "inventory.csv"),
        ("order_recommendations", order_recommendations, "order_recommendations.csv"),
    ):
        if upload is not None:
            uploads[entity] = await _read_upload(upload, default_filename)

    try:
        return ingest_csv_files(request.app.state.settings, uploads)
    except IngestionInputError as exc:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST, detail=str(exc)
        ) from exc


async def _read_upload(upload: UploadFile, default_filename: str) -> CsvUpload:
    filename = upload.filename or default_filename
    return CsvUpload(filename=filename, content=await upload.read())
