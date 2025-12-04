# ---------------------------------------------------------
# install-python.ps1
# Auto-download and install Python 3.12 (64-bit, Windows)
# Default: 3.12.0, system-wide, adds to PATH, quiet install
# ---------------------------------------------------------

param(
    # Full Python version used in the download URL and installer name
    [string]$PyFullVer = "3.12.10",

    # Tag used with the 'py' launcher, typically "3.12"
    [string]$PyTag = "3.12",

    # Install for all users (1) or just current user (0)
    [int]$InstallAllUsers = 1,

    # Add Python to PATH automatically
    [int]$PrependPath = 1
)

Write-Host "== Python $PyFullVer Installer ==" -ForegroundColor Cyan

# --- Step 0: Check if py -3.12 already exists ---
Write-Host "Checking if Python $PyTag is already available via 'py'..." -ForegroundColor Yellow
$existing = $null
try {
    $existing = py -$PyTag --version 2>$null
} catch {
    $existing = $null
}

if ($existing) {
    Write-Host "Python $PyTag already installed: $existing" -ForegroundColor Green
    Write-Host "Nothing to do. Exiting." -ForegroundColor Cyan
    exit 0
}

# --- Step 1: Build download URL ---
$baseUrl = "https://www.python.org/ftp/python/$PyFullVer"
$installerName = "python-$PyFullVer-amd64.exe"
$downloadUrl = "$baseUrl/$installerName"

Write-Host "Download URL: $downloadUrl" -ForegroundColor Cyan

# --- Step 2: Download installer to temp folder ---
$tempDir = [System.IO.Path]::GetTempPath()
$installerPath = Join-Path $tempDir $installerName

Write-Host "Downloading installer to: $installerPath" -ForegroundColor Yellow

try {
    Invoke-WebRequest -Uri $downloadUrl -OutFile $installerPath -UseBasicParsing
    Write-Host "Download complete." -ForegroundColor Green
}
catch {
    Write-Host "ERROR: Failed to download Python installer." -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}

# --- Step 3: Run installer silently ---
Write-Host "Running silent installer (this may take a bit)..." -ForegroundColor Yellow

$arguments = @(
    "/quiet",
    "InstallAllUsers=$InstallAllUsers",
    "PrependPath=$PrependPath",
    "Include_test=0"
)

Write-Host "Installer arguments: $($arguments -join ' ')" -ForegroundColor DarkGray

$process = Start-Process -FilePath $installerPath -ArgumentList $arguments -Wait -PassThru

if ($process.ExitCode -ne 0) {
    Write-Host "ERROR: Python installer exited with code $($process.ExitCode)." -ForegroundColor Red
    exit $process.ExitCode
}

Write-Host "Python $PyFullVer installation completed (ExitCode 0)." -ForegroundColor Green

# --- Step 4: Verify installation with py launcher ---
Write-Host "Verifying installation: py -$PyTag --version" -ForegroundColor Yellow
Start-Sleep -Seconds 3

try {
    $verify = py -$PyTag --version
    if ($verify) {
        Write-Host "SUCCESS: $verify" -ForegroundColor Green
    }
    else {
        Write-Host "WARNING: 'py -$PyTag --version' did not return a version string." -ForegroundColor DarkYellow
    }
}
catch {
    Write-Host "WARNING: Unable to run 'py -$PyTag --version'." -ForegroundColor DarkYellow
    Write-Host $_.Exception.Message -ForegroundColor DarkYellow
}

Write-Host "`nPython $PyFullVer installation helper finished." -ForegroundColor Cyan
Write-Host "If PATH changes are new, you may need to open a *new* terminal." -ForegroundColor Yellow
