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
# LOG: ogni opzione ha la cartella 20_LOG\NAVIGATORE\NAV_<lettera>_<NOME>\ con un file per esecuzione (data-ora),
#      aperto alla fine; a schermo righe STATO;
#      riepilogo di tutte le funzioni in 20_LOG\NAVIGATORE_LOG.txt.
# ---------------------------------------------------------------------------
$ErrorActionPreference = 'Continue'
$env:GIT_TERMINAL_PROMPT = '0'
$Versione = '2026.12.11-unico-h'
$NavFile = $env:MSYS_NAV
$Qui = Split-Path -Parent $NavFile
$DEF = Join-Path $Qui '00_PROGETTO_MASTER_PLAN\MSys_DEF_MSYS_PROJECT'
$DentroMsys = Test-Path -LiteralPath (Join-Path $DEF 'STRUMENTI')
$AGG = Join-Path $DEF 'STRUMENTI\AGGIORNA_TUTTO.ps1'
$FileComandi = Join-Path $Qui 'MSYS_COMANDI.txt'
$NomeNuova = 'MSYS_NUOVA'
$UrlRadice = 'https://github.com/icivixwalter/MSYS_RADICE.git'
$UrlDef = 'https://github.com/icivixwalter/MSys_DEF_MSYS_PROJECT.git'
$LogDir = Join-Path $Qui '20_LOG'
$NavLogDir = Join-Path $LogDir 'NAVIGATORE'
$script:LogFile = Join-Path $LogDir 'NAVIGATORE_LOG.txt'
$script:Avviso = @()
$script:FunLog = $null
$script:FunExtra = @()
$script:FunCodice = ''
$script:FunTitolo = ''
$script:FunPasso = 0
$script:FunOk = 0
$script:FunKo = 0
$script:FunInizio = Get-Date
$script:FunUltimo = [datetime]::MinValue

# ---- LOG -------------------------------------------------------------------
# Registro comune: 20_LOG\NAVIGATORE_LOG.txt, una riga per evento (avvio, voce, inizio e fine di ogni funzione).
# Log di ogni opzione: cartella 20_LOG\NAVIGATORE\NAV_<lettera>_<sotto-lettera>_<NOME>\, un file per esecuzione con data-ora (
# aperto con il Blocco note alla fine), con intestazione, ogni passo, riepilogo, esito e
# tutto l'output dei programmi richiamati. Sempre in aggiunta, mai sovrascritti (CLAUDE.md, sezione 4).
# Fuori da MSYS i log vanno in 20_LOG accanto al navigatore.

function Scrivi-Riga([string]$file, [string]$testo) {
    if (-not $file) { return }
    $d = Split-Path -Parent $file
    if (-not (Test-Path -LiteralPath $d)) { New-Item -ItemType Directory -Force -Path $d | Out-Null }
    Add-Content -LiteralPath $file -Value $testo -Encoding UTF8
}

function Scrivi-Log([string]$evento, [string]$testo) {
    Scrivi-Riga $script:LogFile ('{0}  {1,-8} {2}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $evento, $testo)
}

function Trascorso {
    $t = (Get-Date) - $script:FunInizio
    '{0:00}:{1:00}' -f [int][math]::Floor($t.TotalMinutes), $t.Seconds
}

function Scrivi-Fun([string]$testo) {
    $riga = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + '  ' + $testo
    Scrivi-Riga $script:FunLog $riga
    foreach ($f in $script:FunExtra) { Scrivi-Riga $f $riga }
}

function Inizia-Funzione([string]$codice, [string]$titolo) {
    $script:FunCodice = $codice
    $script:FunTitolo = $titolo
    # un file per ogni esecuzione: nome dell'opzione + data e ora, mai sovrascritto
    # ogni opzione ha la sua cartella: 20_LOG\NAVIGATORE\NAV_<lettera>_<NOME>\NAV_<lettera>_<NOME>_<data-ora>_LOG.txt
    $nomeOpz = 'NAV_' + ($codice -replace '-', '_') + '_' + $titolo
    $script:FunLog = Join-Path (Join-Path $NavLogDir $nomeOpz) ($nomeOpz + '_' + (Get-Date -Format 'yyyy-MM-dd_HH-mm-ss') + '_LOG.txt')
    $script:FunExtra = @()
    $script:FunPasso = 0
    $script:FunOk = 0
    $script:FunKo = 0
    $script:FunInizio = Get-Date
    $script:FunUltimo = [datetime]::MinValue
    Scrivi-Riga $script:FunLog '################################################################################'
    Scrivi-Riga $script:FunLog ('###   LOG NAVIGATORE MSYS   OPZIONE [' + $codice + ']  ' + $titolo)
    Scrivi-Riga $script:FunLog ('###   avvio ' + (Get-Date -Format 'dd/MM/yyyy HH:mm:ss') + '   PC ' + $env:COMPUTERNAME + '   navigatore ' + $Versione)
    Scrivi-Riga $script:FunLog ('###   cartella ' + $Qui)
    Scrivi-Riga $script:FunLog '################################################################################'
    Scrivi-Fun ('==================== INIZIO [' + $codice + '] ' + $titolo)
    Scrivi-Log 'INIZIO' ('[' + $codice + '] ' + $titolo + '   log: ' + $script:FunLog)
    Write-Host ('LOG DI QUESTA FUNZIONE: ' + $script:FunLog) -ForegroundColor DarkGray
}

# riga di stato: a schermo (gialla) e nel log, piu' la barra di avanzamento in alto nella finestra
function Stato([string]$testo) {
    $script:FunPasso++
    $riga = ('STATO  {0}  [{1} {2}]  passo {3}: {4}   (trascorsi {5})' -f (Get-Date -Format 'HH:mm:ss'), $script:FunCodice, $script:FunTitolo, $script:FunPasso, $testo, (Trascorso))
    Write-Host $riga -ForegroundColor Yellow
    Scrivi-Fun $riga
    Write-Progress -Activity ('[' + $script:FunCodice + '] ' + $script:FunTitolo) -Status ('passo ' + $script:FunPasso + ': ' + $testo + '   trascorsi ' + (Trascorso))
}

# esegue un programma esterno: ogni riga a schermo e nel log, la barra mostra righe e tempo (il codice procede)
# restituisce 0 se tutto bene, altrimenti il codice di uscita (1 se l'output contiene righe ERRORE)
function Gira-Esterno([string]$__testo, [scriptblock]$__blocco) {
    Stato $__testo
    $__n = 0
    $__err = 0
    $global:LASTEXITCODE = 0
    & $__blocco 2>&1 | ForEach-Object {
        $__riga = [string]$_
        $__n++
        if ($__riga -cmatch '^\s*ERRORE\b|ESITO CON ERRORI|^fatal:') { $__err++; Write-Host $__riga -ForegroundColor Red } else { Write-Host $__riga }
        Scrivi-Fun ('   | ' + $__riga)
        if (((Get-Date) - $script:FunUltimo).TotalMilliseconds -gt 300) {
            $script:FunUltimo = Get-Date
            $__breve = $__riga.Trim(); if ($__breve.Length -gt 90) { $__breve = $__breve.Substring(0, 90) + '...' }
            Write-Progress -Activity ('[' + $script:FunCodice + '] ' + $script:FunTitolo) -Status ('passo ' + $script:FunPasso + ': ' + $__testo + '   righe ' + $__n + '   trascorsi ' + (Trascorso)) -CurrentOperation $__breve
        }
    }
    $__codice = [int]$LASTEXITCODE
    if ($__codice -eq 0 -and $__err -gt 0) { $__codice = 1 }
    if ($__codice -eq 0) { $script:FunOk++ } else { $script:FunKo++ }
    if ($__codice -eq 0) { $__e = 'OK' } else { $__e = 'ERRORE (codice ' + $__codice + ', righe di errore ' + $__err + ')' }
    $__fine = ('STATO  {0}  [{1} {2}]  passo {3} terminato: {4}, righe {5}   (trascorsi {6})' -f (Get-Date -Format 'HH:mm:ss'), $script:FunCodice, $script:FunTitolo, $script:FunPasso, $__e, $__n, (Trascorso))
    if ($__codice -eq 0) { Write-Host $__fine -ForegroundColor Yellow } else { Write-Host $__fine -ForegroundColor Red }
    Scrivi-Fun $__fine
    return $__codice
}

# esito: 0 = OK, -1 = annullata (nulla toccato), altro = errore
function Fine-Funzione([int]$esito, [string]$nota = '') {
    Write-Progress -Activity ('[' + $script:FunCodice + '] ' + $script:FunTitolo) -Completed
    if ($esito -eq 0) { $e = 'OK'; $col = 'Green' }
    elseif ($esito -lt 0) { $e = 'ANNULLATA'; $col = 'Yellow' }
    else { $e = 'ERRORE (codice ' + $esito + ')'; $col = 'Red' }
    if ($nota) { $e = $e + ' - ' + $nota }
    $riga = ('ESITO  {0}  [{1} {2}]  {3}   durata {4}' -f (Get-Date -Format 'HH:mm:ss'), $script:FunCodice, $script:FunTitolo, $e, (Trascorso))
    $riep = ('RIEPILOGO  [{0} {1}]  passi {2}: riusciti {3}, con errori {4}' -f $script:FunCodice, $script:FunTitolo, $script:FunPasso, $script:FunOk, $script:FunKo)
    Write-Host ''
    Write-Host $riep
    Write-Host $riga -ForegroundColor $col
    Write-Host ('Log: ' + $script:FunLog) -ForegroundColor DarkGray
    Scrivi-Fun $riep
    Scrivi-Fun $riga
    Scrivi-Fun '==================== FINE'
    Scrivi-Log 'FINE' ('[' + $script:FunCodice + '] ' + $e)
    $script:FunExtra = @()
    # il log di ogni opzione si apre da solo alla fine, con riepilogo ed esito in fondo
    Write-Host 'Apro il log di questa opzione ...' -ForegroundColor DarkGray
    Apri-Log
}

function Peggiore([int[]]$codici) {
    foreach ($c in $codici) { if ($c -ne 0) { return $c } }
    return 0
}

function Apri-Log {
    if ($script:FunLog -and (Test-Path -LiteralPath $script:FunLog)) { Start-Process notepad.exe -ArgumentList ('"' + $script:FunLog + '"') }
}

# dopo una funzione: L = apri il suo log, Invio = torna al menu
function Pausa {
    if ($script:FunLog) {
        $p = (Read-Host 'L = riapri il log di questa opzione, Invio = torna al menu').Trim().ToUpper()
        if ($p -eq 'L') { Apri-Log }
    } else {
        Read-Host 'Premi Invio per tornare al menu' | Out-Null
    }
}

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
    Write-Host ('LOG: ' + $script:LogFile + '  e  ' + $NavLogDir + '\') -ForegroundColor DarkGray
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
    Inizia-Funzione 'L' 'ELENCO_COMANDI'
    Stato ('letti ' + $lista.Count + ' comandi da ' + $FileComandi)
    foreach ($r in $lista) { Scrivi-Fun ('   | ' + $r.ID + '  ' + $r.Menu + '  ' + $r.Cmd) }
    if ($lista.Count -gt 0) { Fine-Funzione 0 } else { Fine-Funzione 1 'nessun comando nel file' }
}

function Esegui-Comando($cmdScelto) {
    Clear-Host
    Inizia-Funzione 'C' ('COMANDO_' + $cmdScelto.ID)
    Stato ('scelto ID ' + $cmdScelto.ID + ': ' + $cmdScelto.Sig)
    if ($cmdScelto.Conf -eq 'S') {
        $c = Read-Host ('Comando che modifica file (ID ' + $cmdScelto.ID + '). Digita SI per eseguire, altro = annulla')
        if ($c -ne 'SI') { Write-Host 'Annullato, nulla e'' stato toccato.'; Fine-Funzione -1 'SI non digitato'; Pausa; return }
    }
    $e = Gira-Esterno ('eseguo: ' + $cmdScelto.Cmd) { Set-Location -LiteralPath $Qui; Invoke-Expression $cmdScelto.Cmd }
    Fine-Funzione $e
    Pausa
}

function Scegli-Comando {
    $lista = Leggi-Comandi
    if ($lista.Count -eq 0) {
        Inizia-Funzione 'C' 'COMANDI'
        Fine-Funzione 1 'nessun comando nel file MSYS_COMANDI.txt'
        Pausa; return
    }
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
            'Escape'    { Scrivi-Log 'ANNULLO' 'selettore comandi chiuso con Esc'; return }
        }
    }
}

function Apri-File([string]$codice, [string]$titolo, [string]$file) {
    Inizia-Funzione $codice $titolo
    Stato ('apro ' + $file)
    if (Test-Path -LiteralPath $file) { Start-Process $file; Fine-Funzione 0 }
    else { Fine-Funzione 1 ('file non trovato: ' + $file) }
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
        $mp = Join-Path $DEF 'MASTER_PLAN\MSYS_00_MASTER_PLAN.html'
        switch ($s) {
            'A' { Apri-File 'M-A' 'APRI_MASTER_PLAN' $mp; Pausa }
            'R' {
                Inizia-Funzione 'M-R' 'RIGENERA_MASTER_PLAN'
                Set-Location -LiteralPath $Qui
                $e1 = Gira-Esterno 'genero le pagine (genera_master_plan.py)' { Gira-Py (Join-Path $DEF 'STRUMENTI\genera_master_plan.py') }
                $e2 = Gira-Esterno 'genero il menu (menu_msys.py)' { Gira-Py (Join-Path $DEF 'STRUMENTI\menu_msys.py') }
                Stato ('apro ' + $mp)
                Start-Process $mp
                Fine-Funzione (Peggiore @($e1, $e2))
                Pausa
            }
            'M' {
                Inizia-Funzione 'M-M' 'MASTER_PLAN_MICROPROGETTI'
                $e = Gira-Esterno 'rigenero la sezione generata di ogni microprogetto' { Gira-Agg @('-Azione', 'MASTERPLAN') }
                Fine-Funzione $e
                Pausa
            }
            'C' {
                Inizia-Funzione 'M-C' 'COLLAUDO'
                Stato 'controllo che Access sia chiuso'
                if (Access-Aperto) {
                    Write-Host 'NON ESEGUITO: Access e'' aperto. Chiudilo prima.' -ForegroundColor Yellow
                    Fine-Funzione 1 'Access aperto'
                } else {
                    $e = Gira-Esterno 'collaudo completo: database, struttura, pagine (alcuni minuti)' {
                        Set-Location -LiteralPath $DEF
                        & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $DEF 'STRUMENTI\collaudo_completo.ps1')
                    }
                    Set-Location -LiteralPath $Qui
                    Write-Host ('Risultato: ' + (Join-Path $DEF 'MASTER_PLAN\MSYS_03_COLLAUDO.html'))
                    Fine-Funzione $e
                }
                Pausa
            }
            '0' { return }
        }
    }
}

# commit e push: anteprima (nessuna modifica), poi il SI lo chiede il navigatore, poi l'esecuzione
function Git-ConConferma([string]$codice, [string]$titolo, [string[]]$argomenti, [string]$domanda) {
    Inizia-Funzione $codice $titolo
    $e = Gira-Esterno 'anteprima: repository interessati (nessuna modifica)' { Gira-Agg ($argomenti + @('-Conferma', 'ANTEPRIMA')) }
    if ($e -ne 0) { Fine-Funzione $e 'anteprima non riuscita'; Pausa; return }
    $c = Read-Host $domanda
    if ($c -cne 'SI') { Write-Host 'Annullato, nulla e'' stato toccato.'; Fine-Funzione -1 'SI non digitato'; Pausa; return }
    Scrivi-Fun 'conferma SI digitata'
    $e = Gira-Esterno 'esecuzione' { Gira-Agg ($argomenti + @('-Conferma', 'SI')) }
    Fine-Funzione $e
    Pausa
}

function Menu-Git {
    while ($true) {
        Clear-Host
        Write-Host '***   G  GIT COLLETTIVO' -ForegroundColor Cyan
        Write-Host '  T  STATO      (solo lettura)'
        Write-Host '  P  PULL       (pull --ff-only, mai forzato)'
        Write-Host '  C  COMMIT     (solo locale, chiede il messaggio e SI)'
        Write-Host '  U  PUSH       (chiede SI)'
        Write-Host '  F  MANIFESTI hash (CASA o UFFICIO)'
        Write-Host '  0  torna al menu principale'
        $s = (Read-Host 'Scelta').Trim().ToUpper()
        switch ($s) {
            'T' {
                Inizia-Funzione 'G-T' 'GIT_STATO'
                $e = Gira-Esterno 'stato di ogni repository rispetto a GitHub' { Gira-Agg @('-Azione', 'STATO') }
                Fine-Funzione $e; Pausa
            }
            'P' {
                Inizia-Funzione 'G-P' 'GIT_PULL'
                $e = Gira-Esterno 'pull --ff-only di ogni repository, con backup prima' { Gira-Agg @('-Azione', 'PULL') }
                Fine-Funzione $e; Pausa
            }
            'C' {
                $m = Read-Host 'Messaggio del commit (vuoto = aggiornamento MSYS)'
                if ($m -eq '') { $m = 'aggiornamento MSYS' }
                Git-ConConferma 'G-C' 'GIT_COMMIT' @('-Azione', 'COMMIT', '-Messaggio', $m) 'Per committare questi repository (solo locale) digita SI, altro = annulla'
            }
            'U' {
                Git-ConConferma 'G-U' 'GIT_PUSH' @('-Azione', 'PUSH') 'Per inviare su GitHub questi repository digita SI, altro = annulla'
            }
            'F' {
                $luogo = (Read-Host 'Luogo (UFFICIO o CASA)').Trim().ToUpper()
                Inizia-Funzione 'G-F' 'MANIFESTI_HASH'
                if ($luogo -eq 'UFFICIO' -or $luogo -eq 'CASA') {
                    $e = Gira-Esterno ('manifest hash del codice puro, luogo ' + $luogo) { Gira-Agg @('-Azione', 'MANIFESTI', '-Luogo', $luogo) }
                    Fine-Funzione $e
                } else {
                    Write-Host 'Luogo non valido.'
                    Fine-Funzione -1 ('luogo non valido: ' + $luogo)
                }
                Pausa
            }
            '0' { return }
        }
    }
}

function Salva-Progetti([string]$solo) {
    if ($solo) { Inizia-Funzione 'S-U' 'SALVATAGGIO_UN_PROGETTO' } else { Inizia-Funzione 'S-T' 'SALVATAGGI_TUTTI' }
    Stato 'controllo che Access sia chiuso'
    if (Access-Aperto) { Write-Host 'NON ESEGUITO: Access e'' aperto. Chiudilo prima.' -ForegroundColor Yellow; Fine-Funzione 1 'Access aperto'; Pausa; return }
    $c = Read-Host 'Per creare gli archivi digita SI (altro = annulla)'
    if ($c -ne 'SI') { Write-Host 'Salvataggi annullati, nulla e'' stato toccato.'; Fine-Funzione -1 'SI non digitato'; Pausa; return }
    $sc = Join-Path $DEF 'STRUMENTI\SALVATAGGI_COLLETTIVI.ps1'
    if ($solo) {
        $e = Gira-Esterno ('archivio 7z del progetto ' + $solo) { & powershell -NoProfile -ExecutionPolicy Bypass -File $sc -Solo $solo }
    } else {
        $e = Gira-Esterno 'archivi 7z di tutti i progetti, metadati git, manifest CASA' { & powershell -NoProfile -ExecutionPolicy Bypass -File $sc }
    }
    Fine-Funzione $e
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
            'A' {
                Inizia-Funzione 'R-A' 'AGGIORNA_PROFILI'
                $e = Gira-Esterno 'aggiorno i profili ACCESS di Windows Terminal' { & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $Qui '08_BAT\AGGIORNA_PROFILI_WT.ps1') }
                Fine-Funzione $e; Pausa
            }
            'O' {
                Inizia-Funzione 'R-O' 'APRI_PROFILO'
                $e = Gira-Esterno 'apro il profilo ACCESS MSYS' { & wt -p 'ACCESS MSYS' }
                Fine-Funzione $e; Pausa
            }
            '0' { return }
        }
    }
}

function Ricostruisci-DaZero {
    Clear-Host
    Write-Host '*** Z  RICOSTRUZIONE DA ZERO DA GITHUB' -ForegroundColor Cyan
    Inizia-Funzione 'Z' 'RICOSTRUZIONE'
    # la nuova cartella sta sempre FUORI dalla MSYS in uso: dentro MSYS si sale di una cartella
    if ($DentroMsys) { $base = Split-Path -Parent $Qui } else { $base = $Qui }
    $dest = Join-Path $base $NomeNuova
    Stato ('controllo la destinazione ' + $dest)
    if ((Test-Path -LiteralPath $dest) -and @(Get-ChildItem -LiteralPath $dest -Force).Count -gt 0) {
        Write-Host ($dest + ' esiste ed e'' piena.') -ForegroundColor Yellow
        Write-Host 'Z non cancella e non sovrascrive nulla. Mandala nel cestino a mano, poi lancia di nuovo Z.'
        Fine-Funzione 1 ('destinazione piena: ' + $dest)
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
    if ($c -ne 'SI') { Write-Host 'Annullato, nulla e'' stato toccato.'; Fine-Funzione -1 'SI non digitato'; Pausa; return }
    Scrivi-Fun 'conferma SI digitata'

    Stato ('creo la cartella ' + $dest)
    if (-not (Test-Path -LiteralPath $dest)) { New-Item -ItemType Directory -Path $dest | Out-Null }
    # git clona solo in una cartella vuota: il log dentro MSYS_NUOVA si apre DOPO il clone della radice
    $esito = Gira-Esterno 'clono MSYS_RADICE da GitHub' { git clone $UrlRadice $dest }
    $defNuova = Join-Path $dest '00_PROGETTO_MASTER_PLAN\MSys_DEF_MSYS_PROJECT'
    if ($esito -eq 0) {
        $script:FunExtra = @(Join-Path $dest '20_LOG\RICOSTRUZIONE_LOG.txt')
        Scrivi-Fun ('==================== RICOSTRUZIONE in ' + $dest + '  (log completo anche in ' + $script:FunLog + ')')
        Stato 'preparo la cartella del master plan'
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $defNuova) | Out-Null
        $esito = Gira-Esterno 'clono MSys_DEF_MSYS_PROJECT (master plan e STRUMENTI)' { git clone $UrlDef $defNuova }
    }
    if ($esito -eq 0) {
        $esito = Gira-Esterno 'ricostruisco livelli e repository (RICOSTRUISCI_LIVELLI.ps1)' { & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $defNuova 'STRUMENTI\RICOSTRUISCI_LIVELLI.ps1') }
    }
    Stato 'conto i repository con .git'
    $repo = @(Get-ChildItem -LiteralPath $dest -Recurse -Directory -Force -Filter '.git' -ErrorAction SilentlyContinue).Count
    Write-Host ''
    if ($esito -eq 0) {
        Write-Host ($NomeNuova + ' COMPLETATA DA GITHUB. Repository con .git: ' + $repo) -ForegroundColor Green
        Fine-Funzione 0 ($dest + ', repository con .git: ' + $repo)
    } else {
        Write-Host 'RICOSTRUZIONE CON ERRORI: vedi le righe rosse e il log.' -ForegroundColor Red
        Fine-Funzione $esito ($dest + ', repository con .git: ' + $repo)
    }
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
        Write-Host '  G  git: T stato, P pull, C commit locale (SI), U push (SI), F manifesti CASA o UFFICIO'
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
        Write-Host 'LOG: ogni opzione scrive 20_LOG\NAVIGATORE\NAV_<lettera>_<NOME>\ (una cartella per opzione);'
        Write-Host '     a schermo le righe STATO gialle dicono il passo in corso e il tempo, ESITO dice come e'' finita;'
        Write-Host '     il riepilogo di tutte le funzioni e'' in 20_LOG\NAVIGATORE_LOG.txt.'
        Write-Host '     Ogni esecuzione ha il suo file con data e ora, che si apre da solo alla fine.'
        Write-Host ''
        Write-Host 'ESAME APPROFONDITO: master plan html, menu REGOLE DI PROGRAMMAZIONE,' -ForegroundColor Yellow
        Write-Host '  voce "NAVIGATORE PRINCIPALE: opzioni e uso" (CLAUDE.md, sezione 4).' -ForegroundColor Yellow
        Write-Host '=======================================================================' -ForegroundColor Cyan
        if ($DentroMsys -and (Test-Path -LiteralPath $guida)) {
            $s = (Read-Host 'G = apri la guida completa nel browser, Invio = torna al menu').Trim().ToUpper()
            if ($s -eq 'G') { Apri-File 'A-G' 'GUIDA_NAVIGATORE' $guida; Start-Sleep -Seconds 1; continue }
        } else {
            Read-Host 'Invio = torna al menu (fuori da MSYS la guida si apre dal master plan della MSYS)' | Out-Null
        }
        return
    }
}

# ---- ciclo principale
if ($DentroMsys) {
    Set-Location -LiteralPath $Qui
    Controlla-Versione
}
Scrivi-Log 'AVVIO' ('navigatore unico ' + $Versione + ' in ' + $Qui)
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
