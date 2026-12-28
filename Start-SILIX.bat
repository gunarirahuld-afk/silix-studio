@echo off
setlocal
title SILIX Studio Standalone Server
color 0b
echo ===================================================================
echo                     SILIX - Silicon RTL Studio
echo                    (Local Windows Launcher)
echo ===================================================================
echo.
cd /d "%~dp0"

if not exist "%~dp0.venv\Scripts\uvicorn.exe" (
    echo ERROR: Create the project virtual environment and install requirements first.
    echo Expected: %~dp0.venv\Scripts\uvicorn.exe
    exit /b 1
)

choice /M "Expose this unauthenticated API through a public Cloudflare tunnel"
if errorlevel 2 goto local_only
if not exist "%~dp0cloudflared.exe" (
    echo ERROR: cloudflared.exe was not found beside this script.
    echo Download it from Cloudflare's official documentation, then run this script again.
    exit /b 1
)

if exist "%~dp0.silix-backend.pid" (
    echo ERROR: A backend PID file already exists. Run Stop-SILIX.bat first.
    exit /b 1
)
if exist "%~dp0.silix-cloudflared.pid" (
    echo ERROR: A tunnel PID file already exists. Run Stop-SILIX.bat first.
    exit /b 1
)

echo Starting backend on 127.0.0.1:8000...
set "SILIX_ROOT=%~dp0"
powershell -NoProfile -Command "$p = Start-Process -FilePath (Join-Path $env:SILIX_ROOT '.venv\Scripts\uvicorn.exe') -ArgumentList @('app.main:app', '--host', '127.0.0.1', '--port', '8000') -WorkingDirectory $env:SILIX_ROOT -PassThru -WindowStyle Minimized; $p.Id" > "%~dp0.silix-backend.pid"
if errorlevel 1 (
    echo ERROR: Could not start the SILIX backend.
    del "%~dp0.silix-backend.pid" 2>nul
    exit /b 1
)
echo Backend started. Open http://127.0.0.1:8000
echo Starting the Cloudflare tunnel. Its window will display the public URL.
powershell -NoProfile -Command "$p = Start-Process -FilePath (Join-Path $env:SILIX_ROOT 'cloudflared.exe') -ArgumentList @('tunnel', '--url', 'http://127.0.0.1:8000') -WorkingDirectory $env:SILIX_ROOT -PassThru -WindowStyle Normal; $p.Id" > "%~dp0.silix-cloudflared.pid"
if errorlevel 1 (
    echo ERROR: Could not start the Cloudflare tunnel. The local backend is still running.
    echo Use Stop-SILIX.bat to stop it.
    exit /b 1
)
echo Public tunnel started. Use Stop-SILIX.bat to stop both SILIX processes.
exit /b 0

:local_only
if exist "%~dp0.silix-backend.pid" (
    echo ERROR: A backend PID file already exists. Run Stop-SILIX.bat first.
    exit /b 1
)
set "SILIX_ROOT=%~dp0"
powershell -NoProfile -Command "$p = Start-Process -FilePath (Join-Path $env:SILIX_ROOT '.venv\Scripts\uvicorn.exe') -ArgumentList @('app.main:app', '--host', '127.0.0.1', '--port', '8000') -WorkingDirectory $env:SILIX_ROOT -PassThru -WindowStyle Minimized; $p.Id" > "%~dp0.silix-backend.pid"
if errorlevel 1 (
    echo ERROR: Could not start the SILIX backend.
    del "%~dp0.silix-backend.pid" 2>nul
    exit /b 1
)
echo Backend started locally. Open http://127.0.0.1:8000
echo Use Stop-SILIX.bat to stop this backend.
exit /b 0
