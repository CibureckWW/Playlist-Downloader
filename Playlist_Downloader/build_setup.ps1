# Build the application and the Windows installer.
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\build_setup.ps1
#   powershell -ExecutionPolicy Bypass -File .\build_setup.ps1 -UseSystemPython -SkipInstall
param(
    [switch]$UseSystemPython,
    [switch]$SkipInstall
)

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

$buildArgs = @{}
if ($UseSystemPython) { $buildArgs["UseSystemPython"] = $true }
if ($SkipInstall) { $buildArgs["SkipInstall"] = $true }

& "$PSScriptRoot\build.ps1" @buildArgs
if ($LASTEXITCODE -ne 0) {
    throw "Application build failed with exit code $LASTEXITCODE"
}

$isccCandidates = @(
    "C:\Users\$env:USERNAME\AppData\Local\Programs\Inno Setup 6\ISCC.exe",
    "C:\Program Files (x86)\Inno Setup 6\ISCC.exe",
    "C:\Program Files\Inno Setup 6\ISCC.exe"
)
$iscc = $isccCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $iscc) {
    $command = Get-Command ISCC.exe -ErrorAction SilentlyContinue
    if ($command) { $iscc = $command.Source }
}
if (-not $iscc) {
    throw "Inno Setup 6 (ISCC.exe) not found. Install it with: winget install JRSoftware.InnoSetup"
}

Write-Host ""
Write-Host "Compiling installer ..." -ForegroundColor Cyan
& $iscc "installer.iss"
if ($LASTEXITCODE -ne 0) {
    throw "Inno Setup failed with exit code $LASTEXITCODE"
}

$setup = Get-ChildItem "dist\setup\PlaylistDownloader-Setup-*.exe" |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1
if (-not $setup) {
    throw "Installer was not created in dist\setup"
}

# Keep installers in a dedicated folder outside the source tree.
$setupDir = "D:\PlaylistDownloader_Setup"
New-Item -ItemType Directory -Force -Path $setupDir | Out-Null
Get-ChildItem $setupDir -Filter "PlaylistDownloader-Setup-*.exe" -ErrorAction SilentlyContinue |
    Remove-Item -Force -ErrorAction SilentlyContinue
$target = Join-Path $setupDir $setup.Name
Move-Item -LiteralPath $setup.FullName -Destination $target -Force
Remove-Item "dist\setup" -Recurse -Force -ErrorAction SilentlyContinue

$size = [math]::Round((Get-Item $target).Length / 1MB, 1)
Write-Host ""
Write-Host "Installer ready: $target ($size MB)" -ForegroundColor Green
