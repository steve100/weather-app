param(
    [int]$Port = 8000
)

$ErrorActionPreference = "Stop"

Set-Location -Path $PSScriptRoot

# Activate venv if desired:
# & "$PSScriptRoot\.venv\Scripts\Activate.ps1"

waitress-serve --listen=0.0.0.0:$Port wsgi:app
