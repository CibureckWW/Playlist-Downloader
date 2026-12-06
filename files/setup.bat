@echo off
setlocal
cd /d "%~dp0"

echo ============================================================
echo   Playlist Downloader ^& Exporter - first-time setup
echo ============================================================
echo.

where python >nul 2>nul
if errorlevel 1 (
    echo Python 3.10+ was not found.
    echo Download it from https://www.python.org/downloads/windows/
    echo During installation enable "Add python.exe to PATH".
    pause
    exit /b 1
)

if not exist ".venv\Scripts\python.exe" (
    echo [1/3] Creating virtual environment...
    python -m venv .venv
    if errorlevel 1 goto :error
) else (
    echo [1/3] Virtual environment already exists.
)

echo [2/3] Installing Python dependencies...
".venv\Scripts\python.exe" -m pip install --upgrade pip
".venv\Scripts\python.exe" -m pip install -r requirements.txt
if errorlevel 1 goto :error

echo [3/3] Preparing application resources...
".venv\Scripts\python.exe" tools\generate_icon.py

echo.
echo Setup complete. Starting the application...
echo ffmpeg can be installed from the "Components" window in one click.
echo.
".venv\Scripts\python.exe" app.py
exit /b 0

:error
echo.
echo Setup failed. See the messages above.
pause
exit /b 1
