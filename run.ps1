# run.ps1
Write-Host "Starting Lakehouse Platform..." -ForegroundColor Cyan

# Load .env variables
if (Test-Path ".env") {
    Get-Content .env | ForEach-Object {
        if ($_ -match "^(.*?)=(.*)$") {
            [System.Environment]::SetEnvironmentVariable($matches[1], $matches[2])
        }
    }
} else {
    Write-Error ".env file not found"
    exit 1
}
# Build & start services
Write-Host "Building and starting Docker services..." -ForegroundColor Yellow
docker compose up -d --build
if ($LASTEXITCODE -ne 0) { exit 1 }

Write-Host "Waiting for Postgres to be ready..." -ForegroundColor Yellow
Start-Sleep -Seconds 10


# Bronze Layer
Write-Host "Running Bronze ingestion..." -ForegroundColor Green
docker run --rm `
  --platform linux/amd64 `
  --network lakehouse-platform_default `
  -v ${PWD}\data:/data `
  -v ${PWD}\spark:/app `
  -e DATA_ROOT=/data `
  -e PYTHONPATH=/app `
  apache/spark:3.5.0 `
  /opt/spark/bin/spark-submit /app/jobs/bronze_ingest.py


# Silver Layer
Write-Host "Running Silver transform..." -ForegroundColor Green
docker run --rm `
  --platform linux/amd64 `
  --network lakehouse-platform_default `
  -v ${PWD}\data:/data `
  -v ${PWD}\spark:/app `
  -e DATA_ROOT=/data `
  -e PYTHONPATH=/app `
  apache/spark:3.5.0 `
  /opt/spark/bin/spark-submit /app/jobs/silver_transform.py

# Gold Layer
Write-Host "Running Gold aggregation..." -ForegroundColor Green
docker run --rm `
  --platform linux/amd64 `
  --network lakehouse-platform_default `
  -v ${PWD}\data:/data `
  -v ${PWD}\spark:/app `
  -e DATA_ROOT=/data `
  -e PYTHONPATH=/app `
  -e JDBC_URL=jdbc:postgresql://postgres:5432/analytics `
  -e POSTGRES_USER=lakehouse `
  -e POSTGRES_PASSWORD=lakehouse `
  -e POSTGRES_DB=analytics `
  apache/spark:3.5.0 `
  /opt/spark/bin/spark-submit /app/jobs/gold_aggregate.py

Write-Host "Lakehouse pipeline completed successfully!" -ForegroundColor Cyan
