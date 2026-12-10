# 07_DLL - librerie di sistema per i progetti Access

## Scopo

Questo livello raccoglie l'inventario delle librerie di Office e Access che i database usano come riferimento VBA. Le regole sono in `CLAUDE.md`, sezione 4, "Librerie di sistema (07_DLL)".

## File del livello

| File | Contenuto |
|---|---|
| `LIBRERIE.txt` | fonte unica: una riga per libreria (nome, GUID, versione, descrizione, percorso su questo PC, SHA-256, stato) |
| `MASTER_PLAN_07_DLL.md` | questa pagina |
| `RIPARA_LIBRERIE.bat` | da scrivere: controllo e registrazione delle librerie, senza copiare file |

## Stato inventario (PC di casa, 2026-12-10)

- **7 librerie registrate e presenti:** `MSACC.OLB` (Access 16.0), `msado15.dll` (ADO 6.1), `msado21.tlb` (ADO 2.1), `MSO.DLL` (Office 16.0), `scrrun.dll`, `VBE6EXT.OLB`, `dao360.dll` (vedi sotto).
- **1 riferimento rotto:** `dao360.dll` risulta registrata ma il file al percorso indicato non esiste.
- **8 da verificare:** `comdlg32.dll`, `MSCOMCTL.OCX`, `MSO9.DLL`, `VBACV10.DLL`, `VBACV10D.DLL`, `VBACV20.DLL`, `VBE6.DLL`, `VBE6INTL.DLL` non risultano registrate come riferimenti su questo PC.

## Cose aperte

1. Sistemare il riferimento `dao360.dll` (riparazione di Office o nuova registrazione).
2. Verificare le 8 librerie da verificare: se servono davvero ai database, vanno registrate; se no, la riga si toglie dall'inventario.
3. Rifare la lettura dell'inventario in ufficio e confrontare i risultati (stessi GUID, stesse versioni).
4. I file in `DF14\DLL_LIBRERIE` sono di Office 2007 (cartella `Office12`), mentre il PC ha Office 16: i database che li usano vanno riallineati.
5. Scrivere `RIPARA_LIBRERIE.bat` (modalità di controllo di default, SI prima di registrare, log con data e ora).

## Note

- Nessun file di libreria è committato da questo livello: solo l'inventario. Le librerie Microsoft non si redistribuiscono.
- Ogni modifica a `LIBRERIE.txt` va fatta nello stesso commit della regola o del database che la usa.
