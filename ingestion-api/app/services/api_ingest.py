import os
import json
import requests
from datetime import datetime
from pathlib import Path

DATA_ROOT = Path(os.environ["DATA_ROOT"])
BRONZE_ROOT = DATA_ROOT / "bronze" / "external_api" / "posts"

SOURCE_URL = "https://jsonplaceholder.typicode.com/posts"

def ingest_posts():
    response = requests.get(SOURCE_URL, timeout=30)
    if response.status_code != 200:
        raise RuntimeError("external_api_unavailable")

    payload = response.json()
    if not payload:
        return 0, None

    ingestion_ts = datetime.utcnow()
    partition_path = (
        BRONZE_ROOT
        / f"ingest_date={ingestion_ts.date().isoformat()}"
    )
    partition_path.mkdir(parents=True, exist_ok=True)

    file_name = f"posts_{ingestion_ts.strftime('%Y%m%d%H%M%S%f')}.json"
    file_path = partition_path / file_name

    with open(file_path, "w", encoding="utf-8") as f:
        json.dump(
            {
                "metadata": {
                    "source": "jsonplaceholder",
                    "ingested_at": ingestion_ts.isoformat(),
                    "record_count": len(payload)
                },
                "data": payload
            },
            f,
            ensure_ascii=False
        )

    return len(payload), str(file_path)
