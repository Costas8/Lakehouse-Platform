from fastapi import FastAPI
from app.routers.ingest import router

app = FastAPI(
    title="Lakehouse Ingestion API",
    version="1.0.0"
)

app.include_router(router)
