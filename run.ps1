# ---------------------------------------------------------
# run.ps1
# Activates/uses the virtual environment and runs Waitress
# serving the Flask app defined in wsgi.py as `app`.
# Works on:
#   - Windows (uses .venv\Scripts\Activate.ps1)
#   - Linux/macOS (uses .venv/bin/* directly, e.g. in Docker)
# ---------------------------------------------------------

param(
    [string]$VenvPath = ".venv",
    [int]$Port = 8000
)

Write-Host "== Run NWS Weather App (Waitress) ==" -ForegroundColor Cyan
Write-Host "Venv path: $VenvPath" -ForegroundColor Cyan
Write-Host "Port: $Port" -ForegroundColor Cyan

# Detect Unix-like vs Windows
$onUnix = $IsLinux -or $IsMacOS -or ($PSVersionTable.Platform -eq 'Unix')

if (-not (Test-Path $VenvPath)) {
    Write-Host "ERROR: Virtual environment not found at '$VenvPath'." -ForegroundColor Red
    Write-Host "Run setup.ps1 first, e.g.:" -ForegroundColor Yellow
    Write-Host "    .\setup.ps1" -ForegroundColor Yellow
    exit 1
}

if (-not $onUnix) {
    # -----------------------------
    # Windows branch
    # -----------------------------
    $activate = Join-Path $VenvPath "Scripts\Activate.ps1"

    if (-not (Test-Path $activate)) {
        Write-Host "ERROR: Activation script not found: $activate" -ForegroundColor Red
        exit 1
    }

    Write-Host "Activating virtual environment (Windows)..." -ForegroundColor Yellow
    & $activate

    # Ensure waitress installed
    $waitress = Get-Command "waitress-serve" -ErrorAction SilentlyContinue
    if (-not $waitress) {
        Write-Host "Waitress not found in this venv. Installing..." -ForegroundColor Yellow
        pip install waitress
        $waitress = Get-Command "waitress-serve" -ErrorAction SilentlyContinue
        if (-not $waitress) {
            Write-Host "ERROR: waitress-serve still not found after install." -ForegroundColor Red
            exit 1
        }
    }

    Write-Host "Starting Waitress (Windows): wsgi:app on port $Port..." -ForegroundColor Green
    Write-Host "URL: http://localhost:$Port/" -ForegroundColor Green
    Write-Host "Press Ctrl+C to stop." -ForegroundColor Yellow

    waitress-serve --listen=0.0.0.0:$Port wsgi:app
}
else {
    # -----------------------------
    # Unix / Linux (Docker) branch
    # -----------------------------
    $venvBin   = Join-Path $VenvPath "bin"
    $pythonBin = Join-Path $venvBin "python"
    $pipBin    = Join-Path $venvBin "pip"
    $waitressBin = Join-Path $venvBin "waitress-serve"

    if (-not (Test-Path $pythonBin)) {
        Write-Host "ERROR: venv python not found at: $pythonBin" -ForegroundColor Red
        exit 1
    }
    if (-not (Test-Path $pipBin)) {
        Write-Host "ERROR: venv pip not found at: $pipBin" -ForegroundColor Red
        exit 1
    }

    Write-Host "Ensuring waitress is installed in venv (Unix)..." -ForegroundColor Yellow
    & $pipBin install waitress

    if (-not (Test-Path $waitressBin)) {
        Write-Host "ERROR: waitress-serve not found in venv at: $waitressBin" -ForegroundColor Red
        exit 1
    }

    Write-Host "Starting Waitress (Unix): wsgi:app on port $Port..." -ForegroundColor Green
    Write-Host "URL (from host): http://localhost:$Port/" -ForegroundColor Green
    Write-Host "Press Ctrl+C to stop (in container logs)." -ForegroundColor Yellow

    & $waitressBin --listen=0.0.0.0:$Port wsgi:app
}
