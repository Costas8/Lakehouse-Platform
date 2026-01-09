# inspect.ps1


Write-Host "Lakehouse Platform Inspection Mode" -ForegroundColor Cyan
Write-Host "---------------------------------" -ForegroundColor Cyan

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


# Inspect Postgres (Gold)
Write-Host "`n[1/3] Opening Postgres for Gold table inspection..." -ForegroundColor Yellow
Write-Host "Run the following inside psql:" -ForegroundColor Gray
Write-Host "  SELECT COUNT(*) FROM analytics.user_post_metrics;" -ForegroundColor White
Write-Host "  SELECT * FROM analytics.user_post_metrics ORDER BY user_id;" -ForegroundColor White
Write-Host "Type \\q to exit Postgres when done." -ForegroundColor Gray

docker exec -it lakehouse_postgres `
  psql -U lakehouse -d analytics


# Inspect Gold Parquet
Write-Host "`n[2/3] Launching PySpark for Gold Parquet inspection..." -ForegroundColor Yellow
Write-Host "Suggested commands inside PySpark:" -ForegroundColor Gray
Write-Host '  df = spark.read.parquet("/data/gold/user_post_metrics")'
Write-Host "  df.printSchema()"
Write-Host "  df.count()"
Write-Host "  df.show()"
Write-Host "Type exit() to leave PySpark." -ForegroundColor Gray

docker run -it --rm `
  --platform linux/amd64 `
  -v ${PWD}\data:/data `
  apache/spark:3.5.0 `
  /opt/spark/bin/pyspark


# Inspect Silver Parquet
Write-Host "`n[3/3] Launching PySpark for Silver Parquet inspection..." -ForegroundColor Yellow
Write-Host "Suggested commands inside PySpark:" -ForegroundColor Gray
Write-Host '  df = spark.read.parquet("/data/silver/posts")'
Write-Host "  df.printSchema()"
Write-Host "  df.count()"
Write-Host "  df.show(truncate=False)"
Write-Host "Type exit() to leave PySpark." -ForegroundColor Gray

docker run -it --rm `
  --platform linux/amd64 `
  -v ${PWD}\data:/data `
  apache/spark:3.5.0 `
  /opt/spark/bin/pyspark

Write-Host "`nInspection complete." -ForegroundColor Green
