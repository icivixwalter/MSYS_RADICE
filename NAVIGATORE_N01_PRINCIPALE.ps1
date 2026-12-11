# NAVIGATORE_N01_PRINCIPALE.ps1 - navigatore di MSYS in PowerShell (passo 1)
# Il lanciatore NAVIGATORE_N01_PRINCIPALE.bat avvia questo file.
# Comandi da MSYS_COMANDI.txt (voci C e L). Le voci M G S R I Z restano nel vecchio
# navigatore 08_BAT\NAVIGATORE_N02_DI_SERVIZIO.bat, richiamato dalla voce V, fino alla migrazione.
$ErrorActionPreference = 'Continue'
$Versione = '2026.12.10-passo1-log20'
$Radice = $PSScriptRoot
$FileComandi = Join-Path $Radice 'MSYS_COMANDI.txt'
$FileEsito = Join-Path $env:TEMP 'msys_nav_esito.txt'
# registro del navigatore: sempre nel livello 20 (20_LOG), in aggiunta, mai sovrascritto (CLAUDE.md, sezione 4)
$DirLog = Join-Path $Radice '20_LOG'
$FileLog = Join-Path $DirLog 'NAVIGATORE_LOG.txt'
$VecchioNavigatore = Join-Path $Radice '08_BAT\NAVIGATORE_N02_DI_SERVIZIO.bat'
$script:MostraLista = $false
$script:Comandi = @()

function Leggi-Comandi {
    $lista = @()
    if (-not (Test-Path -LiteralPath $FileComandi)) { return $lista }
    foreach ($riga in (Get-Content -LiteralPath $FileComandi -Encoding UTF8 | Select-Object -Skip 1)) {
        if ($riga.Trim() -eq '') { continue }
        $c = $riga.Split('|')
        if ($c.Count -ge 5) {
            $lista += [pscustomobject]@{ ID = $c[0]; Menu = $c[1]; Cmd = $c[2]; Sig = $c[3]; Conf = $c[4] }
        }
    }
    return $lista
}

function Scrivi-Log([string]$evento, [string]$testo) {
    # una riga per evento, aggiunta in fondo al file: il registro non si cancella
    if (-not (Test-Path -LiteralPath $DirLog)) { New-Item -ItemType Directory -Force -Path $DirLog | Out-Null }
    Add-Content -LiteralPath $FileLog -Value ('{0}  N01  {1,-8} {2}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $evento, $testo) -Encoding UTF8
}

function Controlla-Versione {
    # confronta i file del navigatore con la versione committata: segnala modifiche non su GitHub
    $script:Avviso = @()
    $righe = @(git -C $Radice status --porcelain -- NAVIGATORE_N01_PRINCIPALE.ps1 NAVIGATORE_N01_PRINCIPALE.bat 2>$null)
    if ($LASTEXITCODE -ne 0) {
        $script:Avviso += 'Controllo Git non disponibile: versione del navigatore non verificata.'
        return
    }
    foreach ($r in $righe) {
        if ($r.Length -lt 4) { continue }
        $file = $r.Substring(3).Trim()
        if ($r.StartsWith('??')) {
            $script:Avviso += ($file + ' non e'' ancora su GitHub.')
        } else {
            $script:Avviso += ($file + ' e'' modificato rispetto a GitHub: committa o ripristina prima di una release.')
        }
    }
}

function Mostra-Intestazione {
    Write-Host '************************************************************' -ForegroundColor Cyan
    Write-Host '***   NAVIGATORE MSYS   (disco locale C:)' -ForegroundColor Cyan
    Write-Host ('CARTELLA CORRENTE: ' + $Radice)
    Write-Host ''
    Write-Host 'I COMANDI SONO CARICATI DA MSYS_COMANDI.txt (voci C e L).'
    Write-Host 'Dopo un pull riapri questo navigatore.'
    Write-Host 'N01 (questo) = comandi C e L.  N02 DI SERVIZIO = M G S R I Z, si apre con V.' -ForegroundColor Yellow
    Write-Host ('Versione navigatore: ' + $Versione) -ForegroundColor DarkGray
    Write-Host ('Registro dei lavori: 20_LOG\NAVIGATORE_LOG.txt') -ForegroundColor DarkGray
    foreach ($a in $script:Avviso) { Write-Host ('ATTENZIONE: ' + $a) -ForegroundColor Yellow }
    Write-Host '************************************************************' -ForegroundColor Cyan
    if (Test-Path -LiteralPath $FileEsito) {
        Write-Host '---- ESITO DELL''ULTIMO LAVORO ----' -ForegroundColor Yellow
        Get-Content -LiteralPath $FileEsito | ForEach-Object { Write-Host $_ }
        Write-Host '-----------------------------------' -ForegroundColor Yellow
    }
    Write-Host ''
    Write-Host ''
}

function Mostra-Lista {
    Write-Host ''
    Write-Host '===================== COMANDI IMPORTATI DA MSYS_COMANDI.txt =====================' -ForegroundColor Cyan
    Write-Host ''
    Write-Host '  ID   MENU       SIGNIFICATO'
    foreach ($r in $script:Comandi) { Write-Host ('  {0}   {1,-8}   {2}' -f $r.ID, $r.Menu, $r.Sig) }
    Write-Host ''
    Write-Host '  COMANDO ESEGUITO DA CIASCUN ID:'
    foreach ($r in $script:Comandi) { Write-Host ('  {0}   {1}' -f $r.ID, $r.Cmd) }
    Write-Host ''
    Write-Host '=================================================================================' -ForegroundColor Cyan
}

function Mostra-Menu {
    Clear-Host
    $script:Comandi = Leggi-Comandi
    Mostra-Intestazione
    Write-Host '  C  COMANDI DA FILE  (scegli con le frecce)'
    Write-Host '  L  ELENCO COMANDI IMPORTATI  (schermata, Invio torna al menu)'
    Write-Host '  M  MASTER PLAN      G  GIT COLLETTIVO      S  SALVATAGGI 7z'
    Write-Host '  R  PROFILI WT       I  ISTRUZIONI          Z  COPIA DA GITHUB accanto a MSYS'
    Write-Host '  V  NAVIGATORE N02 DI SERVIZIO  (M G S R I Z: si apre da qui, non cancellarlo)'
    Write-Host '  A  AIUTO: come usare N01 e N02'
    Write-Host '  0  ESCI'
    Write-Host '************************************************************'
}

function Esegui-Comando($r) {
    if ($r.Conf -eq 'S') {
        $conferma = Read-Host ('Comando che modifica file (ID ' + $r.ID + '). Digita SI per eseguire, altro = annulla')
        if ($conferma -ne 'SI') {
            Set-Content -LiteralPath $FileEsito -Value "Annullato, nulla e' stato toccato." -Encoding UTF8
            Scrivi-Log 'ANNULLO' ('ID ' + $r.ID + ' non eseguito: SI non digitato')
            return
        }
    }
    Set-Content -LiteralPath $FileEsito -Value ('ESEGUITO ID ' + $r.ID) -Encoding UTF8
    Set-Location -LiteralPath $Radice
    Scrivi-Log 'COMANDO' ('ID ' + $r.ID + ' - ' + $r.Cmd)
    # l'esito va a schermo e nel file, che compare in alto al prossimo giro del menu
    Invoke-Expression $r.Cmd 2>&1 | Tee-Object -FilePath $FileEsito -Append | Out-Host
    Scrivi-Log 'FINE' ('ID ' + $r.ID + ' terminato, codice ' + $LASTEXITCODE)
    Read-Host 'Premi Invio per tornare al navigatore' | Out-Null
}

function Scegli-Comando {
    $lista = Leggi-Comandi
    if ($lista.Count -eq 0) {
        Write-Host 'Nessun comando nel file MSYS_COMANDI.txt.'
        Read-Host 'Premi Invio per tornare' | Out-Null
        return
    }
    $sel = 0
    while ($true) {
        Clear-Host
        Write-Host 'SELETTORE COMANDI   (frecce su/giu, Invio esegue, Esc annulla)' -ForegroundColor Cyan
        Write-Host ''
        for ($i = 0; $i -lt $lista.Count; $i++) {
            $r = $lista[$i]
            $testo = ('{0}   {1,-8} {2}' -f $r.ID, $r.Menu, $r.Sig)
            if ($i -eq $sel) {
                Write-Host ('> ' + $testo) -BackgroundColor DarkCyan -ForegroundColor White
            } else {
                Write-Host ('  ' + $testo)
            }
        }
        Write-Host ''
        Write-Host ('Comando: ' + $lista[$sel].Cmd) -ForegroundColor DarkGray
        if ($lista[$sel].Conf -eq 'S') {
            Write-Host 'Questo comando chiede SI prima di essere eseguito.' -ForegroundColor Yellow
        }
        $tasto = [Console]::ReadKey($true)
        switch ($tasto.Key) {
            'UpArrow'   { if ($sel -gt 0) { $sel-- } }
            'DownArrow' { if ($sel -lt ($lista.Count - 1)) { $sel++ } }
            'Enter'     { Esegui-Comando $lista[$sel]; return }
            'Escape'    { return }
        }
    }
}

function Mostra-Aiuto {
    Clear-Host
    Write-Host '==================== COME USARE I DUE NAVIGATORI ====================' -ForegroundColor Cyan
    Write-Host ''
    Write-Host 'NAVIGATORE_N01_PRINCIPALE (questo file, apri da NAVIGATORE_N01_PRINCIPALE.bat)'
    Write-Host '  - comandi da MSYS_COMANDI.txt: voce C (selettore con le frecce), voce L (elenco)'
    Write-Host ''
    Write-Host 'NAVIGATORE_N02_DI_SERVIZIO (cartella 08_BAT)'
    Write-Host '  - serve per M (master plan), G (git), S (salvataggi), R (profili), I (istruzioni), Z (copia da GitHub)'
    Write-Host '  - si apre dalla voce V di questo menu, oppure a mano da 08_BAT\NAVIGATORE_N02_DI_SERVIZIO.bat'
    Write-Host '  - NON cancellarlo: finche'' queste voci non sono migrate in N01 e'' l''unico modo per usarle'
    Write-Host '  - quando tutte le voci saranno migrate, resta come copia di riserva'
    Write-Host ''
    Write-Host 'Dopo un pull di GitHub, riapri N01: l''avviso in alto dice se i file non corrispondono a GitHub.'
    Write-Host '====================================================================' -ForegroundColor Cyan
    Write-Host ''
    Read-Host 'Premi Invio per tornare al menu' | Out-Null
}

function Mostra-ElencoPagina {
    Clear-Host
    $script:Comandi = Leggi-Comandi
    Mostra-Lista
    Write-Host ''
    Read-Host 'Premi Invio per tornare al menu principale' | Out-Null
}

function Apri-VecchioNavigatore {
    Set-Location -LiteralPath $Radice
    Scrivi-Log 'APRE' 'navigatore N02 di servizio (08_BAT)'
    & cmd.exe /c $VecchioNavigatore
}

# ---- ciclo principale (non parte se il file viene caricato con dot-sourcing per le prove)
if ($MyInvocation.InvocationName -ne '.') {
    Set-Location -LiteralPath $Radice
    Controlla-Versione
    Scrivi-Log 'AVVIO' ('navigatore N01 versione ' + $Versione)
    while ($true) {
        Mostra-Menu
        $scelta = (Read-Host 'Scelta').Trim().ToUpper()
        if ($scelta -ne '') { Scrivi-Log 'VOCE' ('scelta ' + $scelta) }
        switch ($scelta) {
            'C' { Scegli-Comando }
            'L' { Mostra-ElencoPagina }
            'V' { Apri-VecchioNavigatore }
            'A' { Mostra-Aiuto }
            'M' { Apri-VecchioNavigatore }
            'G' { Apri-VecchioNavigatore }
            'S' { Apri-VecchioNavigatore }
            'R' { Apri-VecchioNavigatore }
            'I' { Apri-VecchioNavigatore }
            'Z' { Apri-VecchioNavigatore }
            '0' { Scrivi-Log 'USCITA' 'navigatore N01 chiuso'; exit 0 }
            default { }
        }
    }
}
