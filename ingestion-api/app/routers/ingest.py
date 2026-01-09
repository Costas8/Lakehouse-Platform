from fastapi import APIRouter, HTTPException
from app.services.api_ingest import ingest_posts
from datetime import datetime

router = APIRouter(prefix="/ingest", tags=["ingestion"])

@router.post("/external-api/posts")
def ingest_external_posts():
    records, path = ingest_posts()
    return {
        "status": "success",
        "records_ingested": records,
        "bronze_path": path,
        "ingested_at": datetime.utcnow().isoformat()
    }
