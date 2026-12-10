@echo off
rem Double-click launcher for MakeApiConfig.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0MakeApiConfig.ps1" %*
echo.
pause
