
# ---------------------------------------------------------
# run-dev.ps1
# Activates the virtual environment and runs the dev server
# via: python run_dev.py
# ---------------------------------------------------------

param(
    [string]$VenvPath = ".venv"
)

Write-Host "== Run NWS Weather App (Dev) ==" -ForegroundColor Cyan
Write-Host "Venv path: $VenvPath" -ForegroundColor Cyan

# --- Check venv exists ---
if (-not (Test-Path $VenvPath)) {
    Write-Host "ERROR: Virtual environment not found at '$VenvPath'." -ForegroundColor Red
    Write-Host "Run setup.ps1 first, e.g.:" -ForegroundColor Yellow
    Write-Host "    .\setup.ps1" -ForegroundColor Yellow
    exit 1
}

# --- Activate venv ---
$activate = Join-Path $VenvPath "Scripts\Activate.ps1"
if (-not (Test-Path $activate)) {
    Write-Host "ERROR: Activation script not found: $activate" -ForegroundColor Red
    exit 1
}

Write-Host "Activating virtual environment..." -ForegroundColor Yellow
& $activate

# --- Check run_dev.py exists ---
if (-not (Test-Path "run_dev.py")) {
    Write-Host "ERROR: run_dev.py not found in current directory." -ForegroundColor Red
    Write-Host "Make sure you're in the project root (where run_dev.py lives)." -ForegroundColor Yellow
    exit 1
}

Write-Host "Starting development server: python run_dev.py" -ForegroundColor Green
Write-Host "Dev URL (default): http://127.0.0.1:5000/" -ForegroundColor Green
Write-Host "Press Ctrl+C to stop." -ForegroundColor Yellow

# --- Run dev server ---
python run_dev.py
