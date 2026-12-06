# Build Playlist Downloader into a single Windows executable.
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\build.ps1
#   powershell -ExecutionPolicy Bypass -File .\build.ps1 -UseSystemPython
param(
    [switch]$UseSystemPython,
    [switch]$SkipInstall
)

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

Write-Host ""
Write-Host "=== Playlist Downloader & Exporter · build ===" -ForegroundColor Cyan

if ($UseSystemPython) {
    $python = "python"
} else {
    if (-not (Test-Path ".venv\Scripts\python.exe")) {
        Write-Host "Creating virtual environment .venv ..." -ForegroundColor Yellow
        python -m venv .venv
    }
    $python = ".venv\Scripts\python.exe"
}

if (-not $SkipInstall) {
    Write-Host "Installing dependencies ..." -ForegroundColor Yellow
    & $python -m pip install --upgrade pip
    & $python -m pip install -r requirements-dev.txt
}

Write-Host "Generating application icon ..." -ForegroundColor Yellow
& $python tools\generate_icon.py

Write-Host "Building single-file executable ..." -ForegroundColor Yellow
& $python -m PyInstaller --noconfirm --clean PlaylistDownloader.spec

if ($LASTEXITCODE -ne 0) {
    throw "PyInstaller failed with exit code $LASTEXITCODE"
}

$exe = Join-Path $PSScriptRoot "dist\PlaylistDownloader.exe"
if (-not (Test-Path $exe)) {
    throw "Build finished, but $exe was not found."
}

$size = [math]::Round((Get-Item $exe).Length / 1MB, 1)
Write-Host ""
Write-Host "Build complete: $exe ($size MB)" -ForegroundColor Green
Write-Host "ffmpeg is installed automatically on first launch via the Components dialog." -ForegroundColor Gray
Write-Host "Settings/cache: D:\Cache\PlaylistDownloader" -ForegroundColor Gray
