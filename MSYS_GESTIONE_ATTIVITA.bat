@echo off
rem Lanciatore del navigatore: il lavoro e' in MSYS_NAVIGATORE.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0MSYS_NAVIGATORE.ps1"
if errorlevel 1 pause
