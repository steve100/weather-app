# ---------------------------------------------------------
# setup.ps1
# Creates a Python virtual environment using a specified
# Python version (default: 3.12), activates it, installs
# requirements.txt, and verifies the environment.
# ---------------------------------------------------------

param(
    [string]$VenvPath = ".venv",
    [string]$PyVer = "3.12"
)

Write-Host "== NWS Weather App Setup ==" -ForegroundColor Cyan
Write-Host "Requested Python version: $PyVer" -ForegroundColor Cyan

# --- Step 1: Verify Python version availability ---
Write-Host "Checking for Python $PyVer..." -ForegroundColor Yellow
$pyCmd = "py -$PyVer --version"
$pyCheck = Invoke-Expression "$pyCmd" 2>$null

if (-not $pyCheck) {
    Write-Host "ERROR: Python $PyVer not found via 'py -$PyVer'." -ForegroundColor Red
    Write-Host "Install the correct version or specify another with -PyVer." -ForegroundColor Red
    exit 1
}

Write-Host "Found: $pyCheck" -ForegroundColor Green

# --- Step 2: Create venv if missing ---
if (-Not (Test-Path $VenvPath)) {
    Write-Host "Creating virtual environment at $VenvPath using Python $PyVer..." -ForegroundColor Yellow
    Invoke-Expression "py -$PyVer -m venv $VenvPath"
    Write-Host "Virtual environment created." -ForegroundColor Green
}
else {
    Write-Host "Virtual environment already exists at $VenvPath." -ForegroundColor DarkYellow
}

# --- Step 3: Activate venv ---
$activate = Join-Path $VenvPath "Scripts\Activate.ps1"

if (-Not (Test-Path $activate)) {
    Write-Host "ERROR: Activation script not found: $activate" -ForegroundColor Red
    exit 1
}

Write-Host "Activating virtual environment..." -ForegroundColor Yellow
& $activate

# --- Step 4: Install dependencies ---
if (Test-Path "requirements.txt") {
    Write-Host "Installing dependencies from requirements.txt..." -ForegroundColor Yellow
    pip install -r requirements.txt
    Write-Host "Dependencies installed." -ForegroundColor Green
}
else {
    Write-Host "WARNING: requirements.txt not found. Skipping dependency install." -ForegroundColor DarkYellow
}

# --- Step 5: Verify Python + pip ---
Write-Host "Python version:" -ForegroundColor Cyan
python --version
pip --version

Write-Host "`nSetup complete! Your environment is ready." -ForegroundColor Cyan
Write-Host "To activate manually later: `n    .\$VenvPath\Scripts\Activate.ps1" -ForegroundColor Yellow
