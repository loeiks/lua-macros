@echo off
rem Double-click to set up (or repair) the macro keyboard. Safe to run again.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\setup.ps1" %*
echo.
pause
