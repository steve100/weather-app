# ---------------------------------------------------------
# clean.ps1
# Removes the virtual environment and common Python caches.
# ---------------------------------------------------------

param(
    [string]$VenvPath = ".venv",
    [switch]$NoPrompt
)

Write-Host "== Cleaning Python environment and caches ==" -ForegroundColor Cyan
Write-Host "Venv path: $VenvPath" -ForegroundColor Cyan

if (-not $NoPrompt) {
    $answer = Read-Host "This will delete '$VenvPath' and Python cache folders. Continue? (y/N)"
    if ($answer -notin @("y", "Y", "yes", "YES")) {
        Write-Host "Aborted." -ForegroundColor Yellow
        exit 0
    }
}

# --- Remove venv ---
if (Test-Path $VenvPath) {
    Write-Host "Removing virtual environment: $VenvPath" -ForegroundColor Yellow
    try {
        Remove-Item -Recurse -Force $VenvPath
        Write-Host "Removed venv: $VenvPath" -ForegroundColor Green
    } catch {
        Write-Host "ERROR: Failed to remove $VenvPath" -ForegroundColor Red
        Write-Host $_.Exception.Message -ForegroundColor Red
    }
}
else {
    Write-Host "Venv not found at: $VenvPath (skipping)" -ForegroundColor DarkYellow
}

# --- Remove cache directories ---
$cacheDirs = @(
    "__pycache__",
    ".pytest_cache",
    ".mypy_cache",
    ".ruff_cache",
    ".tox"
)

foreach ($name in $cacheDirs) {
    Write-Host "Searching for '$name' directories..." -ForegroundColor DarkGray
    Get-ChildItem -Recurse -Directory -Force -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -eq $name } |
        ForEach-Object {
            Write-Host "Removing cache dir: $($_.FullName)" -ForegroundColor Yellow
            try {
                Remove-Item -Recurse -Force $_.FullName
            } catch {
                Write-Host "Failed to remove $($_.FullName)" -ForegroundColor Red
            }
        }
}

# --- Remove coverage file if present ---
$coverageFile = ".coverage"
if (Test-Path $coverageFile) {
    Write-Host "Removing coverage file: $coverageFile" -ForegroundColor Yellow
    try {
        Remove-Item -Force $coverageFile
    } catch {
        Write-Host "Failed to remove $coverageFile" -ForegroundColor Red
    }
}

Write-Host "Clean complete." -ForegroundColor Cyan
