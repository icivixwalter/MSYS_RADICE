@echo off
chcp 65001 >nul
rem ==========================================================================
rem  MSYS_GESTIONE_ATTIVITA.bat - NAVIGATORE unico delle attivita' di MSYS
rem  Unico bat nella cartella madre. Tutti gli altri bat stanno in 08_BAT\.
rem  Menu a lettere: ogni voce apre un sottomenu; 0 torna al livello sopra.
rem  Disco locale C:.
rem
rem  M MASTER PLAN   A apri  R rigenera generale+menu  M microprogetti  C collaudo
rem  G GIT COLLETT.  T stato  P pull  C commit  U push  F manifesti hash
rem  S SALVATAGGI    T tutti i progetti  U un solo progetto
rem  R PROFILI WT    A aggiorna profili  O apri profilo ACCESS MSYS
rem  Z RICOSTRUZIONE DA ZERO  aiuto e doppia conferma SI
rem  I ISTRUZIONI    numeri 1-13 con la spiegazione di ogni attivita'
rem ==========================================================================
setlocal
cd /d "%~dp0"
set "DEF=00_PROGETTO_MASTER_PLAN\MSys_DEF_MSYS_PROJECT"
set "STR=%DEF%\STRUMENTI"
set "AGG=%STR%\AGGIORNA_TUTTO.ps1"
set "BAT=%~dp008_BAT"
set "PS=powershell -NoProfile -ExecutionPolicy Bypass -File"
set "PY=py -3"
where py >nul 2>nul
if errorlevel 1 set "PY=python"

rem ============================ MENU PRINCIPALE ============================
:menu
cls
echo ************************************************************
echo ***   MSYS - GESTIONE ATTIVITA   (disco locale C:)
echo ************************************************************
echo   M  MASTER PLAN
echo   G  GIT COLLETTIVO   (stato, pull, commit, push, manifesti)
echo   S  SALVATAGGI 7z    (Access chiuso)
echo   R  PROFILI WINDOWS TERMINAL
echo   I  ISTRUZIONI D'USO
echo   Z  RICOSTRUZIONE DA ZERO DA GITHUB  (aiuto e doppia conferma)
echo   0  ESCI
echo ************************************************************
set "SCELTA="
set /p "SCELTA=Scelta: "
if /I "%SCELTA%"=="M" goto m_menu
if /I "%SCELTA%"=="G" goto g_menu
if /I "%SCELTA%"=="S" goto s_menu
if /I "%SCELTA%"=="R" goto r_menu
if /I "%SCELTA%"=="I" goto i_menu
if /I "%SCELTA%"=="Z" goto z_ricostruisci
if "%SCELTA%"=="0" goto fine
echo Scelta non valida.
pause
goto menu

rem ============================ M MASTER PLAN ==============================
:m_menu
cls
echo ************************************************************
echo ***   M  MASTER PLAN
echo ************************************************************
echo   A  Apri il master plan generale
echo   R  Rigenera master plan generale e menu, poi apri
echo   M  Rigenera il master plan dei microprogetti
echo   C  Collaudo di tutti i database  (Access chiuso)
echo   0  torna al menu principale
echo ************************************************************
set "SCELTA="
set /p "SCELTA=Scelta: "
if /I "%SCELTA%"=="A" goto m_apri
if /I "%SCELTA%"=="R" goto m_rigenera
if /I "%SCELTA%"=="M" goto m_micro
if /I "%SCELTA%"=="C" goto m_collaudo
if "%SCELTA%"=="0" goto menu
echo Scelta non valida.
pause
goto m_menu

:m_apri
start "" "%~dp0%DEF%\MASTER_PLAN\MSYS_00_MASTER_PLAN.html"
goto m_menu

:m_rigenera
%PY% "%STR%\genera_master_plan.py"
if errorlevel 1 ( echo ERRORE nel master plan generale. & goto fine_azione_m )
%PY% "%STR%\menu_msys.py"
if errorlevel 1 ( echo ERRORE nel menu. & goto fine_azione_m )
start "" "%~dp0%DEF%\MASTER_PLAN\MSYS_00_MASTER_PLAN.html"
goto fine_azione_m

:m_micro
%PS% "%AGG%" -Azione MASTERPLAN
goto fine_azione_m

:m_collaudo
call :controlla_access
if errorlevel 1 goto fine_azione_m
call "%~dp0%DEF%\COLLAUDO_MSYS.bat"
goto m_menu

:fine_azione_m
echo.
echo --- fine azione ---
pause
goto m_menu

rem ============================ G GIT COLLETTIVO ===========================
:g_menu
cls
echo ************************************************************
echo ***   G  GIT COLLETTIVO
echo ************************************************************
echo   T  STATO      (solo lettura)
echo   P  PULL       (pull --ff-only, mai forzato)
echo   C  COMMIT     (solo locale, chiede messaggio e SI)
echo   U  PUSH       (solo repository con commit pendenti, chiede SI)
echo   F  MANIFESTI hash (CASA o UFFICIO)
echo   0  torna al menu principale
echo ************************************************************
set "SCELTA="
set /p "SCELTA=Scelta: "
if /I "%SCELTA%"=="T" goto g_stato
if /I "%SCELTA%"=="P" goto g_pull
if /I "%SCELTA%"=="C" goto g_commit
if /I "%SCELTA%"=="U" goto g_push
if /I "%SCELTA%"=="F" goto g_manifesti
if "%SCELTA%"=="0" goto menu
echo Scelta non valida.
pause
goto g_menu

:g_stato
%PS% "%AGG%" -Azione STATO
goto fine_azione_g

:g_pull
%PS% "%AGG%" -Azione PULL
goto fine_azione_g

:g_commit
set "MSG="
set /p "MSG=Messaggio del commit (vuoto = aggiornamento MSYS): "
if "%MSG%"=="" set "MSG=aggiornamento MSYS"
%PS% "%AGG%" -Azione COMMIT -Messaggio "%MSG%"
goto fine_azione_g

:g_push
%PS% "%AGG%" -Azione PUSH
goto fine_azione_g

:g_manifesti
set "LUOGO="
set /p "LUOGO=Luogo (UFFICIO o CASA): "
if /I "%LUOGO%"=="UFFICIO" ( %PS% "%AGG%" -Azione MANIFESTI -Luogo UFFICIO & goto fine_azione_g )
if /I "%LUOGO%"=="CASA" ( %PS% "%AGG%" -Azione MANIFESTI -Luogo CASA & goto fine_azione_g )
echo Luogo non valido: scrivi UFFICIO oppure CASA.
goto fine_azione_g

:fine_azione_g
echo.
echo --- fine azione ---
pause
goto g_menu

rem ============================ S SALVATAGGI ===============================
:s_menu
cls
echo ************************************************************
echo ***   S  SALVATAGGI 7z  (Access chiuso, chiede SI)
echo ************************************************************
echo   T  Tutti i progetti
echo   U  Un solo progetto
echo   0  torna al menu principale
echo ************************************************************
set "SCELTA="
set /p "SCELTA=Scelta: "
if /I "%SCELTA%"=="T" goto s_tutti
if /I "%SCELTA%"=="U" goto s_uno
if "%SCELTA%"=="0" goto menu
echo Scelta non valida.
pause
goto s_menu

:s_tutti
set "SOLO="
goto s_esegui

:s_uno
set "SOLO="
set /p "SOLO=Progetto, es. DF14: "
if "%SOLO%"=="" goto s_menu

:s_esegui
call :controlla_access
if errorlevel 1 goto fine_azione_s
set "CONF="
set /p "CONF=Per creare gli archivi digita SI: "
if not "%CONF%"=="SI" ( echo Salvataggi annullati. & goto fine_azione_s )
if "%SOLO%"=="" (
    %PS% "%STR%\SALVATAGGI_COLLETTIVI.ps1"
) else (
    %PS% "%STR%\SALVATAGGI_COLLETTIVI.ps1" -Solo "%SOLO%"
)
goto fine_azione_s

:fine_azione_s
echo.
echo --- fine azione ---
pause
goto s_menu

rem ============================ R PROFILI WT ===============================
:r_menu
cls
echo ************************************************************
echo ***   R  PROFILI WINDOWS TERMINAL
echo ************************************************************
echo   A  Aggiorna i profili ACCESS  (backup di settings.json prima)
echo   O  Apri il profilo ACCESS MSYS
echo   0  torna al menu principale
echo ************************************************************
set "SCELTA="
set /p "SCELTA=Scelta: "
if /I "%SCELTA%"=="A" goto r_aggiorna
if /I "%SCELTA%"=="O" goto r_apri
if "%SCELTA%"=="0" goto menu
echo Scelta non valida.
pause
goto r_menu

:r_aggiorna
call "%BAT%\AGGIORNA_PROFILI_WT.bat"
goto r_menu

:r_apri
wt -p "ACCESS MSYS"
goto r_menu

:z_ricostruisci
cls
echo ************************************************************
echo ***   Z  RICOSTRUZIONE DA ZERO DA GITHUB  (aiuto)
echo ************************************************************
echo Cosa fa questa voce:
echo  1. controlla che Access sia chiuso;
echo  2. sposta TUTTE le cartelle di MSYS (repository, master plan, 08_BAT,
echo     06_SALVATAGGI, database, log) nella cartella di backup
echo     ..\MSYS_VECCHIA_data-ora  (niente viene cancellato);
echo  3. scarica da GitHub MSys_DEF_MSYS_PROJECT e poi tutti i repository;
echo  4. ricrea i livelli di cartelle.
echo.
echo Cosa resta: questo navigatore e i file liberi della radice.
echo Cosa NON torna da GitHub: database .mdb, archivi 06_SALVATAGGI, log.
echo Quelli si ricopiano a mano dalla cartella MSYS_VECCHIA_data-ora.
echo ************************************************************
set "CONF="
set /p "CONF=Per continuare digita SI (altro = annulla): "
if /I not "%CONF%"=="SI" ( echo Annullato, nulla e' stato toccato. & pause & goto menu )
echo.
echo ULTIMA CONFERMA: la cartella MSYS verra' ricostruita da GitHub.
set "CONF="
set /p "CONF=Digita di nuovo SI per procedere (altro = annulla): "
if /I not "%CONF%"=="SI" ( echo Annullato, nulla e' stato toccato. & pause & goto menu )
call :controlla_access
if errorlevel 1 ( pause & goto menu )
for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyy_MM_dd_HHmmss"') do set "STAMP=%%i"
set "ZROOT=%~dp0"
set "ZVECCHIA=%~dp0..\MSYS_VECCHIA_%STAMP%"
echo Sposto le cartelle in "%ZVECCHIA%" ...
powershell -NoProfile -Command "New-Item -ItemType Directory -Path $env:ZVECCHIA -Force | Out-Null; Get-ChildItem -LiteralPath $env:ZROOT -Directory -Force | Where-Object { $_.Name -ne '.git' } | ForEach-Object { Move-Item -LiteralPath $_.FullName -Destination $env:ZVECCHIA }"
if errorlevel 1 ( echo ERRORE nello spostamento: controlla la cartella MSYS_VECCHIA. & pause & goto menu )
if not exist "%DEF%\.git" git clone https://github.com/icivixwalter/MSys_DEF_MSYS_PROJECT.git "%DEF%"
if errorlevel 1 ( echo ERRORE: clone di MSys_DEF_MSYS_PROJECT non riuscito. & pause & goto menu )
echo Ricostruisco livelli e repository da GitHub ...
%PS% "%STR%\RICOSTRUISCI_LIVELLI.ps1"
if errorlevel 1 ( echo RICOSTRUZIONE CON ERRORI: vedi sopra. ) else ( echo RICOSTRUZIONE COMPLETATA. )
echo.
echo Cartella precedente conservata in: %ZVECCHIA%
echo Da ricopiare a mano: database .mdb e archivi 06_SALVATAGGI.
pause
goto menu

rem ============================ I ISTRUZIONI ===============================
:i_menu
cls
echo ************************************************************
echo ***   I  ISTRUZIONI D'USO - scegli il numero dell'attivita'
echo ************************************************************
echo 1    Apri il master plan generale                 (M - A)
echo 2    Rigenera master plan generale e menu         (M - R)
echo 3    Rigenera il master plan dei microprogetti    (M - M)
echo 4    Collaudo di tutti i database                 (M - C)
echo 5    Stato git                                    (G - T)
echo 6    Pull collettivo                              (G - P)
echo 7    Commit collettivo                            (G - C)
echo 8    Push collettivo                              (G - U)
echo 9    Manifesti hash                               (G - F)
echo 10   Salvataggi di tutti i progetti               (S - T)
echo 11   Salvataggi di un solo progetto               (S - U)
echo 12   Aggiorna i profili Windows Terminal          (R - A)
echo 13   Apri il profilo ACCESS MSYS                  (R - O)
echo 0    torna al menu principale                    
echo ************************************************************
set "IST="
set /p "IST=Attivita': "
if "%IST%"=="1" goto ist1
if "%IST%"=="2" goto ist2
if "%IST%"=="3" goto ist3
if "%IST%"=="4" goto ist4
if "%IST%"=="5" goto ist5
if "%IST%"=="6" goto ist6
if "%IST%"=="7" goto ist7
if "%IST%"=="8" goto ist8
if "%IST%"=="9" goto ist9
if "%IST%"=="10" goto ist10
if "%IST%"=="11" goto ist11
if "%IST%"=="12" goto ist12
if "%IST%"=="13" goto ist13
if "%IST%"=="0" goto menu
echo Scelta non valida.
pause
goto i_menu

:ist1
echo 1  APRI IL MASTER PLAN GENERALE
echo Apre MSYS_00_MASTER_PLAN.html cosi' com'e' gia' generato. Non rigenera niente.
echo Per consultare il progetto parti dalla guida MSYS_07 (menu a sinistra).
goto ist_fine
:ist2
echo 2  RIGENERA MASTER PLAN GENERALE E MENU
echo Esegue genera_master_plan.py (pagine HTML e inventario) e menu_msys.py
echo (menu MSYS_MENU.js), poi apre il master plan. Usala dopo modifiche ai .md del livello 0.
echo Non tocca i master plan dei microprogetti (per quelli usa la 3).
goto ist_fine
:ist3
echo 3  RIGENERA IL MASTER PLAN DEI MICROPROGETTI
echo Per ogni microprogetto con OBJECT e database aggiorna solo la sezione GENERATA
echo del suo master plan. Legge i database in sola lettura: Access puo' restare aperto.
echo Saltati i microprogetti senza database o senza i marcatori GENERATO.
goto ist_fine
:ist4
echo 4  COLLAUDO DI TUTTI I DATABASE
echo Richiede Access CHIUSO. Lancia il collaudo: compila i database su copie in TEMP,
echo controlla collegamenti rotti, Declare senza PtrSafe, riferimenti VBA mancanti.
echo Esito in MSYS_03_COLLAUDO. Va fatto prima del push (13 - 8).
goto ist_fine
:ist5
echo 5  STATO GIT (solo lettura)
echo Per ogni repository mostra branch, modifiche locali e commit avanti/indietro
echo rispetto a GitHub (dopo un fetch). Non cambia niente.
goto ist_fine
:ist6
echo 6  PULL COLLETTIVO (git pull --ff-only)
echo Aggiorna i repository da GitHub. Mai forzato: quelli non aggiornabili in modo
echo pulito sono elencati e si risolvono a mano. All'UFFICIO si usa questa.
goto ist_fine
:ist7
echo 7  COMMIT COLLETTIVO (solo locale)
echo Mostra i repository con modifiche locali, chiede un messaggio e la parola SI,
echo poi committa ciascuno. NON fa push: l'invio su GitHub e' la voce 8.
echo Il file .gitignore resta escluso secondo .git\info\exclude di ogni repository.
goto ist_fine
:ist8
echo 8  PUSH COLLETTIVO
echo Invia su GitHub solo i repository con commit pendenti e senza divergenza.
echo Chiede SI prima di inviare. I repository divergenti sono saltati.
echo Ordine consigliato a CASA: stato, collaudo (4), manifesti CASA (9), poi push (8).
goto ist_fine
:ist9
echo 9  MANIFESTI HASH
echo Chiede il luogo (CASA o UFFICIO) e genera il manifest SHA-256 del codice puro
echo (cartella OBJECT) di ogni microprogetto in 05_HASH. Serve al confronto (MSYS_00 #14).
goto ist_fine
:ist10
echo 10  SALVATAGGI DI TUTTI I PROGETTI
echo Richiede Access CHIUSO e la parola SI. Crea un archivio con data per ogni
echo microprogetto in 06_SALVATAGGI. Non cancella mai un archivio esistente.
echo Log: 06_SALVATAGGI\SALVATAGGI_LOG.txt. Non va su GitHub.
goto ist_fine
:ist11
echo 11  SALVATAGGI DI UN SOLO PROGETTO
echo Come la 10, ma per un solo progetto, per esempio DF14.
goto ist_fine
:ist12
echo 12  AGGIORNA I PROFILI WINDOWS TERMINAL
echo Lancia 08_BAT\AGGIORNA_PROFILI_WT.bat: crea o aggiorna i profili ACCESS (cartella,
echo colore, comando Claude Code). Backup di settings.json prima di scrivere.
echo Se una cartella del profilo manca non scrive nulla. Dettagli: MSYS_08.
goto ist_fine
:ist13
echo 13  APRI IL PROFILO ACCESS MSYS
echo Apre una scheda di Windows Terminal nella cartella MSYS con Claude Code.
echo Richiede che il profilo sia gia' creato con la 12.
goto ist_fine

:ist_fine
echo.
pause
goto i_menu

rem ============================ FINE ======================================
:fine
endlocal
exit /b 0

rem ---- sottoprogramma: esce con errorlevel 1 se MSACCESS e' aperto ----
:controlla_access
tasklist /FI "IMAGENAME eq MSACCESS.EXE" 2>nul | find /I "MSACCESS.EXE" >nul
if errorlevel 1 exit /b 0
echo NON ESEGUITO: Access e' aperto. Chiudilo prima di continuare.
exit /b 1
