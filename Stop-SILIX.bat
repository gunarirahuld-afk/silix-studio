@echo off
setlocal
title Stop SILIX Studio
set "SILIX_ROOT=%~dp0"

if exist "%~dp0.silix-cloudflared.pid" (
    set "SILIX_PID_FILE=%~dp0.silix-cloudflared.pid"
    set "SILIX_EXPECTED=%~dp0cloudflared.exe"
    call :stop_tracked_process
    if errorlevel 1 (
        echo WARNING: Could not verify or stop the tracked Cloudflare process; its PID file was kept.
    ) else (
        del "%~dp0.silix-cloudflared.pid" 2>nul
    )
)

if exist "%~dp0.silix-backend.pid" (
    set "SILIX_PID_FILE=%~dp0.silix-backend.pid"
    set "SILIX_EXPECTED=%~dp0.venv\Scripts\uvicorn.exe"
    call :stop_tracked_process
    if errorlevel 1 (
        echo WARNING: Could not verify or stop the tracked backend process; its PID file was kept.
    ) else (
        del "%~dp0.silix-backend.pid" 2>nul
    )
)

echo Stop operation completed. Review any warnings above for processes that could not be stopped.
exit /b 0

:stop_tracked_process
powershell -NoProfile -Command "$raw = Get-Content -LiteralPath $env:SILIX_PID_FILE -ErrorAction SilentlyContinue; if ($raw -notmatch '^\d+$') { Write-Error 'Invalid SILIX PID file'; exit 1 }; $p = Get-Process -Id ([int]$raw) -ErrorAction SilentlyContinue; if (-not $p) { exit 0 }; if (-not $p.Path -or ($p.Path -ine $env:SILIX_EXPECTED)) { Write-Error 'PID no longer belongs to the expected SILIX executable'; exit 1 }; try { Stop-Process -Id $p.Id -Force -ErrorAction Stop } catch { Write-Error $_; exit 1 }"
exit /b %errorlevel%
