# ---------------------------------------------------------
# task.ps1
# Simple task runner / dispatcher for the NWS Weather App.
# ---------------------------------------------------------

[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [ValidateSet("help", "setup", "run", "dev", "clean", "install-python", IgnoreCase = $true)]
    [string]$Task = "help",

    [string]$VenvPath = ".venv",
    [int]$Port = 8000,

    # Tag used by py launcher (e.g., 3.12, 3.13, 3.14)
    [Alias("PyVer")]
    [string]$PyTag = "3.12",

    # Full version used by installer (e.g., 3.12.0, 3.13.10)
    [string]$PyFullVer = "3.12.0",

    [switch]$NoPrompt
)

$ErrorActionPreference = "Stop"

Set-Location -Path $PSScriptRoot

function Show-Help {
    Write-Host "`n==============================" -ForegroundColor Cyan
    Write-Host "   NWS Weather App Task Runner" -ForegroundColor Cyan
    Write-Host "==============================`n" -ForegroundColor Cyan

    Write-Host "Usage:" -ForegroundColor Yellow
    Write-Host "  .\task.ps1 <task> [options]`n"

    Write-Host "Tasks:" -ForegroundColor Yellow
    Write-Host "  help              Show this help message"
    Write-Host "  setup             Create venv + install dependencies"
    Write-Host "  run               Run Waitress server (prod mode)"
    Write-Host "  dev               Run development server (Flask)"
    Write-Host "  clean             Remove venv + Python caches"
    Write-Host "  install-python    Download and install Python`n"

    Write-Host "Common Options:" -ForegroundColor Yellow
    Write-Host "  -VenvPath <path>     Virtual environment folder (default .venv)"
    Write-Host "  -Port <number>       Port for 'run' task (default 8000)"
    Write-Host "  -PyTag <version>     Python tag for py launcher (default 3.12)"
    Write-Host "                       (alias: -PyVer)"
    Write-Host "  -PyFullVer <ver>     Full Python version for installer (default 3.12.0)"
    Write-Host "  -NoPrompt            Skip confirmation prompts (clean)`n"

    Write-Host "Examples:" -ForegroundColor Yellow
    Write-Host "  .\task.ps1 setup"
    Write-Host "  .\task.ps1 setup -PyTag 3.13"
    Write-Host "  .\task.ps1 setup -PyVer 3.13"
    Write-Host "  .\task.ps1 run -Port 8080"
    Write-Host "  .\task.ps1 dev"
    Write-Host "  .\task.ps1 clean -NoPrompt"
    Write-Host "  .\task.ps1 install-python -PyFullVer 3.13.10 -PyTag 3.13`n"

    Write-Host "Done." -ForegroundColor Cyan
}

function Ensure-Script {
    param([string]$Name)
    if (-not (Test-Path $Name)) {
        Write-Host "ERROR: Required script '$Name' not found in $PSScriptRoot" -ForegroundColor Red
        exit 1
    }
}

# --- HELP HANDLER ---
if ($Task -eq "help") {
    Show-Help
    exit 0
}

# --- AUTO-ELEVATE for install-python ---
if ($Task -eq "install-python") {
    $currentIdentity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($currentIdentity)
    $isAdmin = $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

    if (-not $isAdmin) {
        Write-Host "Restarting task.ps1 as Administrator for 'install-python'..." -ForegroundColor Yellow

        # Build argument list for elevated PowerShell
        $argList = "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`" install-python -PyFullVer `"$PyFullVer`" -PyTag `"$PyTag`""

        Start-Process -FilePath "powershell.exe" -Verb RunAs -ArgumentList $argList
        exit 0
    }
}

Write-Host "== Task: $Task ==" -ForegroundColor Cyan

switch ($Task.ToLower()) {

    "setup" {
        Ensure-Script "setup.ps1"
        Write-Host "Running setup.ps1 (VenvPath=$VenvPath, PyVer/PyTag=$PyTag)..." -ForegroundColor Yellow
        & "$PSScriptRoot\setup.ps1" -VenvPath $VenvPath -PyVer $PyTag
    }

    "run" {
        Ensure-Script "run.ps1"
        Write-Host "Running run.ps1 (VenvPath=$VenvPath, Port=$Port)..." -ForegroundColor Yellow
        & "$PSScriptRoot\run.ps1" -VenvPath $VenvPath -Port $Port
    }

    "dev" {
        Ensure-Script "run-dev.ps1"
        Write-Host "Running run-dev.ps1 (VenvPath=$VenvPath)..." -ForegroundColor Yellow
        & "$PSScriptRoot\run-dev.ps1" -VenvPath $VenvPath
    }

    "clean" {
        Ensure-Script "clean.ps1"
        Write-Host "Running clean.ps1 (VenvPath=$VenvPath, NoPrompt=$NoPrompt)..." -ForegroundColor Yellow
        if ($NoPrompt) {
            & "$PSScriptRoot\clean.ps1" -VenvPath $VenvPath -NoPrompt
        } else {
            & "$PSScriptRoot\clean.ps1" -VenvPath $VenvPath
        }
    }

    "install-python" {
        Ensure-Script "install-python.ps1"
        Write-Host "Running install-python.ps1 (PyFullVer=$PyFullVer, PyTag=$PyTag)..." -ForegroundColor Yellow
        & "$PSScriptRoot\install-python.ps1" -PyFullVer $PyFullVer -PyTag $PyTag
    }
}

sleep 5
Write-Host "Task '$Task' finished." -ForegroundColor Green
