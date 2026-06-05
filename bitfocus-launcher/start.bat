@echo off
title Bitfocus Companion
echo.
echo  ===================================
echo   Bitfocus Companion Launcher
echo  ===================================
echo.

:: Find node.exe
set "NODE=node"
if exist "%~dp0companion\.cache\node-runtime\node-v22.22.2-win-x64\node.exe" (
    set "NODE=%~dp0companion\.cache\node-runtime\node-v22.22.2-win-x64\node.exe"
)

:: Start server in background
echo  Starting server on port 8000...
start /b "" "%NODE%" "%~dp0companion\dist\main.js" --admin-address 127.0.0.1 --admin-port 8000 --log-level info > "%~dp0companion.log" 2>&1

:: Wait for server to start
echo  Waiting for server...
timeout /t 5 /nobreak > nul

:: Open browser
echo  Opening browser...
start http://127.0.0.1:8000

echo.
echo  Server running at http://127.0.0.1:8000
echo  Press Ctrl+C to stop, or close this window.
echo.

:: Keep running and tail the log
type "%~dp0companion.log" 2>nul
pause
