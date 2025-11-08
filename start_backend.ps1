# Start Backend Server for Windows
# This script starts the backend using waitress (Windows-compatible)

Write-Host "Starting Backend Server..." -ForegroundColor Cyan

$backendDir = "src\apps\backend"
$venvPython = "venv\Scripts\python.exe"

if (-not (Test-Path $venvPython)) {
    Write-Host "Error: Virtual environment not found at venv\Scripts\python.exe" -ForegroundColor Red
    Write-Host "Please make sure you have created and activated the virtual environment" -ForegroundColor Yellow
    exit 1
}

# Set PYTHONPATH
$env:PYTHONPATH = (Resolve-Path $backendDir).Path

# Change to backend directory
Push-Location $backendDir

try {
    Write-Host "Starting server on http://127.0.0.1:8080..." -ForegroundColor Green
    & "..\..\..\$venvPython" -m waitress-serve --listen 127.0.0.1:8080 server:app
} catch {
    Write-Host "Error starting server: $_" -ForegroundColor Red
    Pop-Location
    exit 1
} finally {
    Pop-Location
}


