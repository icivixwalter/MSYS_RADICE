@echo off
rem NAVIGATORE_N01_PRINCIPALE.bat - NAVIGATORE UNICO di MSYS. Il PowerShell sta in questo stesso file.
rem Dentro MSYS: menu completo. Fuori da MSYS (es. PROGETTI_MDB): solo Z (ricostruzione da zero) e A.
chcp 65001 >nul
set "MSYS_NAV=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$t=[IO.File]::ReadAllText($env:MSYS_NAV,[Text.Encoding]::UTF8); $m='#<'+'PS>'; & ([scriptblock]::Create($t.Substring($t.IndexOf($m)+$m.Length)))"
if errorlevel 1 pause
exit /b
#<PS>
# ---------------------------------------------------------------------------
# NAVIGATORE MSYS - UNICO. Questo file (.bat) contiene anche il PowerShell: non servono altri file.
# Dentro MSYS: menu completo (C L M G S R Z A 0).
# Fuori da MSYS (per esempio in PROGETTI_MDB): solo Z (ricostruzione da zero) e A.
# Z crea MSYS_NUOVA FUORI dalla MSYS in uso e la riempie da GitHub (MSYS_RADICE, master plan,
# poi RICOSTRUISCI_LIVELLI.ps1 che clona tutti i repository della mappa). Non scrive mai dentro la MSYS
# da cui parte: funziona anche con il navigatore dentro MSYS, senza conflitti.
#   navigatore dentro MSYS  -> MSYS_NUOVA nella cartella sopra (es. PROGETTI_MDB\MSYS_NUOVA)
#   navigatore fuori MSYS   -> MSYS_NUOVA accanto al navigatore
# ---------------------------------------------------------------------------
$ErrorActionPreference = 'Continue'
$env:GIT_TERMINAL_PROMPT = '0'
$Versione = '2026.12.11-unico-d'
$NavFile = $env:MSYS_NAV
$Qui = Split-Path -Parent $NavFile
$DEF = Join-Path $Qui '00_PROGETTO_MASTER_PLAN\MSys_DEF_MSYS_PROJECT'
$DentroMsys = Test-Path -LiteralPath (Join-Path $DEF 'STRUMENTI')
$AGG = Join-Path $DEF 'STRUMENTI\AGGIORNA_TUTTO.ps1'
$FileComandi = Join-Path $Qui 'MSYS_COMANDI.txt'
$NomeNuova = 'MSYS_NUOVA'
$UrlRadice = 'https://github.com/icivixwalter/MSYS_RADICE.git'
$UrlDef = 'https://github.com/icivixwalter/MSys_DEF_MSYS_PROJECT.git'
$script:LogFile = $null
$script:Avviso = @()

function Scrivi-Log([string]$evento, [string]$testo) {
    # registro in aggiunta, mai sovrascritto (CLAUDE.md, sezione 4): 20_LOG della MSYS in uso
    if (-not $script:LogFile) { return }
    $d = Split-Path -Parent $script:LogFile
    if (-not (Test-Path -LiteralPath $d)) { New-Item -ItemType Directory -Force -Path $d | Out-Null }
    Add-Content -LiteralPath $script:LogFile -Value ('{0}  {1,-8} {2}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $evento, $testo) -Encoding UTF8
}

function Pausa { Read-Host 'Premi Invio per tornare al menu' | Out-Null }

function Access-Aperto { [bool](Get-Process -Name MSACCESS -ErrorAction SilentlyContinue) }

function Gira-Py([string]$script) {
    if (Get-Command py -ErrorAction SilentlyContinue) { & py -3 $script } else { & python $script }
}

function Gira-Agg([string[]]$argomenti) {
    & powershell -NoProfile -ExecutionPolicy Bypass -File $AGG @argomenti
}

function Controlla-Versione {
    # avviso se il navigatore non corrisponde a GitHub (modificato o non committato)
    $script:Avviso = @()
    $righe = @(git -C $Qui status --porcelain -- NAVIGATORE_N01_PRINCIPALE.bat 2>$null)
    foreach ($r in $righe) {
        if ($r.Length -ge 4) { $script:Avviso += ($r.Substring(3).Trim() + ' non corrisponde a GitHub: committa o ripristina prima di una release.') }
    }
}

function Mostra-Intestazione {
    Write-Host '************************************************************' -ForegroundColor Cyan
    Write-Host ('***   NAVIGATORE MSYS UNICO   versione ' + $Versione) -ForegroundColor Cyan
    Write-Host ('CARTELLA: ' + $Qui)
    if ($DentroMsys) {
        Write-Host 'Dentro una MSYS: tutte le voci sono disponibili.'
    } else {
        Write-Host 'FUORI DA MSYS: sono disponibili solo Z (ricostruzione) e A.' -ForegroundColor Yellow
    }
    foreach ($a in $script:Avviso) { Write-Host ('ATTENZIONE: ' + $a) -ForegroundColor Yellow }
    Write-Host '************************************************************' -ForegroundColor Cyan
}

function Leggi-Comandi {
    $lista = @()
    if (-not (Test-Path -LiteralPath $FileComandi)) { return $lista }
    foreach ($riga in (Get-Content -LiteralPath $FileComandi -Encoding UTF8 | Select-Object -Skip 1)) {
        if ($riga.Trim() -eq '') { continue }
        $c = $riga.Split('|')
        if ($c.Count -ge 5) { $lista += [pscustomobject]@{ ID = $c[0]; Menu = $c[1]; Cmd = $c[2]; Sig = $c[3]; Conf = $c[4] } }
    }
    return $lista
}

function Mostra-Lista {
    Clear-Host
    $lista = Leggi-Comandi
    Write-Host '===================== COMANDI IMPORTATI DA MSYS_COMANDI.txt =====================' -ForegroundColor Cyan
    Write-Host '  ID   MENU       SIGNIFICATO'
    foreach ($r in $lista) { Write-Host ('  {0}   {1,-8}   {2}' -f $r.ID, $r.Menu, $r.Sig) }
    Write-Host ''
    Write-Host '  COMANDO ESEGUITO DA CIASCUN ID:'
    foreach ($r in $lista) { Write-Host ('  {0}   {1}' -f $r.ID, $r.Cmd) }
    Write-Host '=================================================================================' -ForegroundColor Cyan
}

function Esegui-Comando($r) {
    if ($r.Conf -eq 'S') {
        $c = Read-Host ('Comando che modifica file (ID ' + $r.ID + '). Digita SI per eseguire, altro = annulla')
        if ($c -ne 'SI') { Write-Host 'Annullato, nulla e'' stato toccato.'; Scrivi-Log 'ANNULLO' ('ID ' + $r.ID); Pausa; return }
    }
    Set-Location -LiteralPath $Qui
    Scrivi-Log 'COMANDO' ('ID ' + $r.ID + ' - ' + $r.Cmd)
    Invoke-Expression $r.Cmd 2>&1 | Out-Host
    Scrivi-Log 'FINE' ('ID ' + $r.ID + ' terminato')
    Pausa
}

function Scegli-Comando {
    $lista = Leggi-Comandi
    if ($lista.Count -eq 0) { Write-Host 'Nessun comando nel file MSYS_COMANDI.txt.'; Pausa; return }
    $sel = 0
    while ($true) {
        Clear-Host
        Write-Host 'SELETTORE COMANDI   (frecce su/giu, Invio esegue, Esc annulla)' -ForegroundColor Cyan
        Write-Host ''
        for ($i = 0; $i -lt $lista.Count; $i++) {
            $r = $lista[$i]
            $testo = ('{0}   {1,-8} {2}' -f $r.ID, $r.Menu, $r.Sig)
            if ($i -eq $sel) { Write-Host ('> ' + $testo) -BackgroundColor DarkCyan -ForegroundColor White } else { Write-Host ('  ' + $testo) }
        }
        Write-Host ''
        Write-Host ('Comando: ' + $lista[$sel].Cmd) -ForegroundColor DarkGray
        if ($lista[$sel].Conf -eq 'S') { Write-Host 'Questo comando chiede SI prima di essere eseguito.' -ForegroundColor Yellow }
        $tasto = [Console]::ReadKey($true)
        switch ($tasto.Key) {
            'UpArrow'   { if ($sel -gt 0) { $sel-- } }
            'DownArrow' { if ($sel -lt ($lista.Count - 1)) { $sel++ } }
            'Enter'     { Esegui-Comando $lista[$sel]; return }
            'Escape'    { return }
        }
    }
}

function Menu-Master {
    while ($true) {
        Clear-Host
        Write-Host '***   M  MASTER PLAN' -ForegroundColor Cyan
        Write-Host '  A  Apri il master plan generale'
        Write-Host '  R  Rigenera master plan generale e menu, poi apri'
        Write-Host '  M  Rigenera il master plan dei microprogetti'
        Write-Host '  C  Collaudo di tutti i database  (Access chiuso)'
        Write-Host '  0  torna al menu principale'
        $s = (Read-Host 'Scelta').Trim().ToUpper()
        switch ($s) {
            'A' { Start-Process (Join-Path $DEF 'MASTER_PLAN\MSYS_00_MASTER_PLAN.html') }
            'R' {
                Set-Location -LiteralPath $Qui
                Gira-Py (Join-Path $DEF 'STRUMENTI\genera_master_plan.py')
                Gira-Py (Join-Path $DEF 'STRUMENTI\menu_msys.py')
                Start-Process (Join-Path $DEF 'MASTER_PLAN\MSYS_00_MASTER_PLAN.html')
                Pausa
            }
            'M' { Gira-Agg @('-Azione', 'MASTERPLAN'); Pausa }
            'C' {
                if (Access-Aperto) { Write-Host 'NON ESEGUITO: Access e'' aperto. Chiudilo prima.' -ForegroundColor Yellow }
                else { Set-Location -LiteralPath $DEF; & cmd.exe /c (Join-Path $DEF 'COLLAUDO_MSYS.bat') }
                Pausa
            }
            '0' { return }
        }
    }
}

function Menu-Git {
    while ($true) {
        Clear-Host
        Write-Host '***   G  GIT COLLETTIVO' -ForegroundColor Cyan
        Write-Host '  T  STATO      (solo lettura)'
        Write-Host '  P  PULL       (pull --ff-only, mai forzato)'
        Write-Host '  C  COMMIT     (solo locale, chiede il messaggio)'
        Write-Host '  U  PUSH       (chiede SI)'
        Write-Host '  F  MANIFESTI hash (CASA o UFFICIO)'
        Write-Host '  0  torna al menu principale'
        $s = (Read-Host 'Scelta').Trim().ToUpper()
        switch ($s) {
            'T' { Gira-Agg @('-Azione', 'STATO'); Pausa }
            'P' { Gira-Agg @('-Azione', 'PULL'); Pausa }
            'C' {
                $m = Read-Host 'Messaggio del commit (vuoto = aggiornamento MSYS)'
                if ($m -eq '') { $m = 'aggiornamento MSYS' }
                Gira-Agg @('-Azione', 'COMMIT', '-Messaggio', $m); Pausa
            }
            'U' { Gira-Agg @('-Azione', 'PUSH'); Pausa }
            'F' {
                $l = (Read-Host 'Luogo (UFFICIO o CASA)').Trim().ToUpper()
                if ($l -eq 'UFFICIO' -or $l -eq 'CASA') { Gira-Agg @('-Azione', 'MANIFESTI', '-Luogo', $l) } else { Write-Host 'Luogo non valido.' }
                Pausa
            }
            '0' { return }
        }
    }
}

function Salva-Progetti([string]$solo) {
    if (Access-Aperto) { Write-Host 'NON ESEGUITO: Access e'' aperto. Chiudilo prima.' -ForegroundColor Yellow; Pausa; return }
    $c = Read-Host 'Per creare gli archivi digita SI (altro = annulla)'
    if ($c -ne 'SI') { Write-Host 'Salvataggi annullati, nulla e'' stato toccato.'; Pausa; return }
    $sc = Join-Path $DEF 'STRUMENTI\SALVATAGGI_COLLETTIVI.ps1'
    if ($solo) { & powershell -NoProfile -ExecutionPolicy Bypass -File $sc -Solo $solo }
    else { & powershell -NoProfile -ExecutionPolicy Bypass -File $sc }
    Pausa
}

function Menu-Salvataggi {
    while ($true) {
        Clear-Host
        Write-Host '***   S  SALVATAGGI 7z  (Access chiuso, chiede SI)' -ForegroundColor Cyan
        Write-Host '  T  Tutti i progetti'
        Write-Host '  U  Un solo progetto'
        Write-Host '  0  torna al menu principale'
        $s = (Read-Host 'Scelta').Trim().ToUpper()
        switch ($s) {
            'T' { Salva-Progetti '' }
            'U' { $p = (Read-Host 'Progetto, es. DF14').Trim(); if ($p -ne '') { Salva-Progetti $p } }
            '0' { return }
        }
    }
}

function Menu-Profili {
    while ($true) {
        Clear-Host
        Write-Host '***   R  PROFILI WINDOWS TERMINAL' -ForegroundColor Cyan
        Write-Host '  A  Aggiorna i profili ACCESS  (backup di settings.json prima)'
        Write-Host '  O  Apri il profilo ACCESS MSYS'
        Write-Host '  0  torna al menu principale'
        $s = (Read-Host 'Scelta').Trim().ToUpper()
        switch ($s) {
            'A' { & cmd.exe /c (Join-Path $Qui '08_BAT\AGGIORNA_PROFILI_WT.bat'); Pausa }
            'O' { & wt -p 'ACCESS MSYS'; Pausa }
            '0' { return }
        }
    }
}

function Ricostruisci-DaZero {
    Clear-Host
    Write-Host '*** Z  RICOSTRUZIONE DA ZERO DA GITHUB' -ForegroundColor Cyan
    # la nuova cartella sta sempre FUORI dalla MSYS in uso: dentro MSYS si sale di una cartella
    if ($DentroMsys) { $base = Split-Path -Parent $Qui } else { $base = $Qui }
    $dest = Join-Path $base $NomeNuova
    if ((Test-Path -LiteralPath $dest) -and @(Get-ChildItem -LiteralPath $dest -Force).Count -gt 0) {
        Write-Host ($dest + ' esiste ed e'' piena.') -ForegroundColor Yellow
        Write-Host 'Z non cancella e non sovrascrive nulla. Mandala nel cestino a mano, poi lancia di nuovo Z.'
        Pausa; return
    }
    Write-Host ''
    Write-Host 'COSA FA:'
    Write-Host ('  1. crea la cartella vuota ' + $dest)
    Write-Host '  2. clona da GitHub MSYS_RADICE (navigatore, file liberi, MSYS_COMANDI.txt)'
    Write-Host '  3. clona da GitHub MSys_DEF_MSYS_PROJECT (master plan e STRUMENTI)'
    Write-Host '  4. lancia RICOSTRUISCI_LIVELLI.ps1: clona o aggiorna tutti i repository della mappa e crea i livelli'
    Write-Host 'NON TORNA DA GITHUB: database .mdb, 06_SALVATAGGI, 20_LOG (copiali a mano dalla vecchia MSYS).'
    Write-Host ('La MSYS in uso (' + $Qui + ') non viene toccata. Nulla viene cancellato o sovrascritto.')
    Write-Host ''
    $c = Read-Host ('Per creare ' + $NomeNuova + ' digita SI (altro = annulla)')
    if ($c -ne 'SI') { Write-Host 'Annullato, nulla e'' stato toccato.'; Pausa; return }

    if (-not (Test-Path -LiteralPath $dest)) { New-Item -ItemType Directory -Path $dest | Out-Null }
    $precLog = $script:LogFile
    $script:LogFile = $null
    $esito = 0
    # git clona solo in una cartella vuota: il registro si apre DOPO il clone della radice
    Write-Host 'Clono MSYS_RADICE da GitHub ...'
    $out = (git clone --quiet $UrlRadice $dest 2>&1) -join ' '
    if ($LASTEXITCODE -ne 0) {
        $esito = 1
        Write-Host ('ERRORE clone MSYS_RADICE: ' + $out) -ForegroundColor Red
    } else {
        $script:LogFile = Join-Path $dest '20_LOG\RICOSTRUZIONE_LOG.txt'
        Scrivi-Log 'INIZIO' ('Z in ' + $dest)
        Scrivi-Log 'RADICE' 'MSYS_RADICE clonata'
    }
    $defNuova = Join-Path $dest '00_PROGETTO_MASTER_PLAN\MSys_DEF_MSYS_PROJECT'
    if ($esito -eq 0) {
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $defNuova) | Out-Null
        $out = (git clone --quiet $UrlDef $defNuova 2>&1) -join ' '
        if ($LASTEXITCODE -ne 0) { $esito = 1; Scrivi-Log 'ERRORE' ('clone master plan: ' + $out); Write-Host ('ERRORE clone master plan: ' + $out) -ForegroundColor Red }
    }
    if ($esito -eq 0) {
        Write-Host 'Ricostruisco livelli e repository da GitHub ...'
        & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $defNuova 'STRUMENTI\RICOSTRUISCI_LIVELLI.ps1') 2>&1 |
            ForEach-Object { Write-Host $_; Scrivi-Log 'RICOS' ([string]$_) }
        $esito = $LASTEXITCODE
    }
    $repo = @(Get-ChildItem -LiteralPath $dest -Recurse -Directory -Force -Filter '.git' -ErrorAction SilentlyContinue).Count
    Write-Host ''
    if ($esito -eq 0) {
        Write-Host ($NomeNuova + ' COMPLETATA DA GITHUB. Repository con .git: ' + $repo) -ForegroundColor Green
        Scrivi-Log 'FINE' ('completata, repository con .git: ' + $repo)
    } else {
        Write-Host ('RICOSTRUZIONE CON ERRORI: vedi sopra e 20_LOG\RICOSTRUZIONE_LOG.txt dentro ' + $NomeNuova + '.') -ForegroundColor Red
        Scrivi-Log 'FINE' 'con errori'
    }
    $script:LogFile = $precLog
    Pausa
}

function Mostra-Aiuto {
    $guida = Join-Path $DEF 'MASTER_PLAN\MSYS_00_CLAUDE_REGOLE.html'
    while ($true) {
        Clear-Host
        Write-Host '==================== AIUTO - NAVIGATORE MSYS UNICO ====================' -ForegroundColor Cyan
        Write-Host ''
        Write-Host '  C  comandi da MSYS_COMANDI.txt: frecce, Invio esegue, Esc annulla (01 stato, 02 pull, 03 push)'
        Write-Host '  L  elenco dei comandi di MSYS_COMANDI.txt'
        Write-Host '  M  master plan: A apri, R rigenera generale e menu, M microprogetti, C collaudo (Access chiuso)'
        Write-Host '  G  git: T stato, P pull, C commit locale, U push (chiede SI), F manifesti CASA o UFFICIO'
        Write-Host '  S  salvataggi 7z: T tutti, U un progetto (Access chiuso, chiede SI)'
        Write-Host '  R  profili Windows Terminal: A aggiorna, O apri profilo ACCESS MSYS'
        Write-Host '  Z  ricostruzione da zero: crea MSYS_NUOVA fuori dalla MSYS in uso e la riempie da GitHub'
        Write-Host '     (dentro MSYS: nella cartella sopra, es. PROGETTI_MDB; fuori: accanto al navigatore)'
        Write-Host '  0  esci'
        Write-Host ''
        Write-Host 'A casa:     inizio G-T, G-P;  fine M-C, G-F CASA, S-T, G-U con SI.'
        Write-Host 'In ufficio: solo G-T, G-P, G-F UFFICIO. Niente push e niente salvataggi.'
        Write-Host 'Ogni voce torna al menu con Invio. Le voci che modificano file chiedono SI.'
        Write-Host ''
        Write-Host 'ESAME APPROFONDITO: master plan html, menu REGOLE DI PROGRAMMAZIONE,' -ForegroundColor Yellow
        Write-Host '  voce "NAVIGATORE PRINCIPALE: opzioni e uso" (CLAUDE.md, sezione 4).' -ForegroundColor Yellow
        Write-Host '=======================================================================' -ForegroundColor Cyan
        if ($DentroMsys -and (Test-Path -LiteralPath $guida)) {
            $s = (Read-Host 'G = apri la guida completa nel browser, Invio = torna al menu').Trim().ToUpper()
            if ($s -eq 'G') { Start-Process $guida; Scrivi-Log 'GUIDA' 'aperta la guida del navigatore nel master plan'; continue }
        } else {
            Read-Host 'Invio = torna al menu (fuori da MSYS la guida si apre dal master plan della MSYS)' | Out-Null
        }
        return
    }
}

# ---- ciclo principale
if ($DentroMsys) {
    Set-Location -LiteralPath $Qui
    $script:LogFile = Join-Path $Qui '20_LOG\NAVIGATORE_LOG.txt'
    Controlla-Versione
    Scrivi-Log 'AVVIO' ('navigatore unico ' + $Versione)
}
while ($true) {
    Clear-Host
    Mostra-Intestazione
    if ($DentroMsys) {
        Write-Host '  C  COMANDI DA FILE (frecce)    L  ELENCO COMANDI'
        Write-Host '  M  MASTER PLAN                  G  GIT COLLETTIVO'
        Write-Host '  S  SALVATAGGI 7z                R  PROFILI WINDOWS TERMINAL'
    }
    Write-Host ('  Z  RICOSTRUZIONE DA ZERO: crea ' + $NomeNuova + ' fuori da MSYS e la riempie da GitHub')
    Write-Host '  A  AIUTO (sintesi; guida completa nel master plan)'
    Write-Host '  0  ESCI'
    Write-Host '************************************************************'
    $s = (Read-Host 'Scelta').Trim().ToUpper()
    if ($s -ne '') { Scrivi-Log 'VOCE' $s }
    switch ($s) {
        'C' { if ($DentroMsys) { Scegli-Comando } }
        'L' { if ($DentroMsys) { Mostra-Lista; Pausa } }
        'M' { if ($DentroMsys) { Menu-Master } }
        'G' { if ($DentroMsys) { Menu-Git } }
        'S' { if ($DentroMsys) { Menu-Salvataggi } }
        'R' { if ($DentroMsys) { Menu-Profili } }
        'Z' { Ricostruisci-DaZero }
        'A' { Mostra-Aiuto }
        '0' { Scrivi-Log 'USCITA' 'navigatore chiuso'; exit 0 }
    }
}
