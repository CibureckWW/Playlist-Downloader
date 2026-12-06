@echo off
setlocal
cd /d "%~dp0"

if exist ".venv\Scripts\python.exe" (
    ".venv\Scripts\python.exe" app.py
) else (
    where python >nul 2>nul
    if errorlevel 1 (
        echo Python 3.10+ is required. Install it from https://www.python.org/downloads/windows/
        pause
        exit /b 1
    )
    python app.py
)
if errorlevel 1 pause
