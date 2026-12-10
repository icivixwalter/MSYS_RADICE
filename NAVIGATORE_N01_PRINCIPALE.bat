@echo off
rem Avvia il navigatore principale di MSYS (il lavoro e' in NAVIGATORE_N01_PRINCIPALE.ps1)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0NAVIGATORE_N01_PRINCIPALE.ps1"
if errorlevel 1 pause
