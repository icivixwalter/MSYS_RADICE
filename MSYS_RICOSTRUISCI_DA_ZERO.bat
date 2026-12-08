@echo off
rem MSYS_RICOSTRUISCI_DA_ZERO.bat - nella radice MSYS (repository MSYS_RADICE).
rem Uso: dopo aver clonato MSYS_RADICE nella cartella MSYS vuota, lanciare questo file.
rem Clona MSys_DEF_MSYS_PROJECT (lo script di ricostruzione sta li') e poi ricostruisce tutti i repository.
setlocal
set "MSYS=%~dp0"
set "DEF=%MSYS%00_PROGETTO_MASTER_PLAN\MSys_DEF_MSYS_PROJECT"

if not exist "%MSYS%.git" (
    echo Questa cartella non e' un repository MSYS_RADICE.
    echo Prima clonarla in una cartella vuota MSYS:
    echo   git clone https://github.com/icivixwalter/MSYS_RADICE.git "%MSYS%"
    pause
    exit /b 2
)

if not exist "%DEF%\.git" (
    echo Clono MSys_DEF_MSYS_PROJECT in "%DEF%" ...
    git clone https://github.com/icivixwalter/MSys_DEF_MSYS_PROJECT.git "%DEF%"
    if errorlevel 1 (
        echo ERRORE: clone di MSys_DEF_MSYS_PROJECT non riuscito.
        pause
        exit /b 1
    )
)

echo Ricostruzione dei livelli e dei repository ...
powershell -NoProfile -ExecutionPolicy Bypass -File "%DEF%\STRUMENTI\RICOSTRUISCI_LIVELLI.ps1"
set "RC=%errorlevel%"
echo.
if "%RC%"=="0" (echo RICOSTRUZIONE COMPLETATA) else (echo RICOSTRUZIONE CON ERRORI, vedi sopra)
pause
exit /b %RC%
