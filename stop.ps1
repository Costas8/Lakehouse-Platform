# stop.ps1

Write-Host "Stopping Lakehouse Platform..." -ForegroundColor Yellow

docker compose down

Write-Host "Services stopped. Data preserved." -ForegroundColor Green
