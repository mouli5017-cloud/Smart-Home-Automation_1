@echo off
title SmartHomeAutomation
cd /d "%~dp0"

echo ========================================
echo   SmartHomeAutomation - Quick Start
echo ========================================
echo.

if exist venv\Scripts\activate.bat (
    call venv\Scripts\activate.bat
    echo [OK] Virtual environment activated
) else (
    echo [..] Creating virtual environment...
    python -m venv venv
    call venv\Scripts\activate.bat
    echo [OK] Virtual environment created
)

echo [..] Installing dependencies...
pip install -r requirements.txt -q
echo [OK] Dependencies installed

echo [..] Running migrations...
python manage.py migrate --run-syncdb >nul 2>&1
echo [OK] Migrations applied

echo [..] Starting server...
start /b python manage.py runserver 0.0.0.0:8000 >nul 2>&1

echo [..] Waiting for server to be ready...
:waitloop
timeout /t 2 /nobreak >nul
powershell -Command "try { $r = Invoke-WebRequest -Uri 'http://127.0.0.1:8000/health/' -UseBasicParsing -TimeoutSec 2; if ($r.StatusCode -eq 200) { exit 0 } } catch { exit 1 }" >nul 2>&1
if errorlevel 1 goto waitloop

echo [OK] Server is ready!
start http://127.0.0.1:8000
echo.
echo ========================================
echo   Press Ctrl+C in this window to stop
echo ========================================
echo.
waitfor nothing /t 999999 >nul 2>&1

pause
