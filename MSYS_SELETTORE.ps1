# MSYS_SELETTORE.ps1 - selettore con le frecce dei comandi di MSYS_COMANDI.txt
# Uso: powershell -File MSYS_SELETTORE.ps1 "percorso\MSYS_COMANDI.txt"
#      frecce su/giu = scorre, Invio = esegue quello selezionato (stampa l'ID), Esc = annulla (uscita 1)
#      -Elenca = stampa solo gli ID caricati, senza interfaccia (per le prove)
param(
    [Parameter(Mandatory = $true)][string]$File,
    [switch]$Elenca
)
$ErrorActionPreference = 'Stop'

$items = New-Object System.Collections.ArrayList
foreach ($riga in (Get-Content -LiteralPath $File -Encoding UTF8 | Select-Object -Skip 1)) {
    if ($riga.Trim() -eq '') { continue }
    $c = $riga.Split('|')
    if ($c.Count -ge 5) {
        [void]$items.Add([pscustomobject]@{ ID = $c[0]; Menu = $c[1]; Cmd = $c[2]; Sig = $c[3]; Conf = $c[4] })
    }
}
if ($items.Count -eq 0) { Write-Host 'Nessun comando nel file.'; exit 2 }

if ($Elenca) {
    foreach ($r in $items) { Write-Output ($r.ID + ' ' + $r.Menu) }
    exit 0
}

$sel = 0
function Disegna {
    [Console]::Clear()
    Write-Host 'SELETTORE COMANDI   (frecce su/giu, Invio esegue, Esc annulla)' -ForegroundColor Cyan
    Write-Host ('Elenco da MSYS_COMANDI.txt  -  ' + $items.Count + ' comandi') -ForegroundColor DarkGray
    Write-Host ''
    for ($i = 0; $i -lt $items.Count; $i++) {
        $r = $items[$i]
        $testo = ('{0}   {1,-8} {2}' -f $r.ID, $r.Menu, $r.Sig)
        if ($i -eq $sel) {
            Write-Host ('> ' + $testo) -BackgroundColor DarkCyan -ForegroundColor White
        } else {
            Write-Host ('  ' + $testo)
        }
    }
    Write-Host ''
    Write-Host ('Comando: ' + $items[$sel].Cmd) -ForegroundColor DarkGray
    if ($items[$sel].Conf -eq 'S') {
        Write-Host 'Questo comando chiede SI prima di essere eseguito.' -ForegroundColor Yellow
    }
}

Disegna
try { [Console]::CursorVisible = $false } catch { }
while ($true) {
    $k = [Console]::ReadKey($true)
    switch ($k.Key) {
        'UpArrow'   { if ($sel -gt 0) { $sel-- } }
        'DownArrow' { if ($sel -lt $items.Count - 1) { $sel++ } }
        'Enter'     { try { [Console]::CursorVisible = $true } catch { }; Write-Output $items[$sel].ID; exit 0 }
        'Escape'    { try { [Console]::CursorVisible = $true } catch { }; exit 1 }
    }
    Disegna
}
