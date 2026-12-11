# DONE - attivita' eseguite (MSYS)

Elenco delle attivita' gia' completate. Le attivita' in corso e da fare sono in `TODO.md`. La stessa lista e' in `CLAUDE.md`, sezione 4: i file devono restare uguali.

Aggiornato: 2026-12-11

## ESEGUITE (DONE)

- Menu del master plan: tendina dei menu completi accanto al campo di ricerca (`STRUMENTI\menu_msys.py`, regola in sezione 5); prova in Edge senza finestra: 43 voci, scelta DF14, ricerca dentro il menu scelto, ritorno a tutti i menu. **Non committato.**
- Navigatore unico: N02 accorpato in N01 (PowerShell dentro il `.bat`), voce `Z` che crea `MSYS_NUOVA` vuota e la riempie da GitHub, senza script separati. Eliminati: `08_BAT\NAVIGATORE_N02_DI_SERVIZIO.bat`, `NAVIGATORE_N01_PRINCIPALE.ps1`, `MSYS_SELETTORE.ps1`, `MSYS_RICOSTRUISCI_DA_ZERO.bat`, `STRUMENTI\COPIA_DA_GITHUB.ps1`; voce 04 tolta da `MSYS_COMANDI.txt`. Prova a casa: menu fuori e dentro MSYS con input simulato. Commit locali `b3b5bcd` (radice), `893e5bc` (master plan), `9eaa780` (`08_BAT`), non ancora pushati.
- Navigatore PowerShell, passo 1 (menu C con selettore a frecce, voce L, avviso Git): commit locale `e8c1d17`.
- Inventario librerie `07_DLL\LIBRERIE.txt`: pubblicato su GitHub, commit `061b0b8`.
- Regole sulle librerie in CLAUDE.md, sezione 4, e master plan del livello `07_DLL`: commit `afc968e` (radice) e `63f63eb` (master plan).
- Navigatori N01 PRINCIPALE e N02 DI SERVIZIO, aiuto `A`, voce `L` a schermata: commit `49a201e` (radice), `ba0761d` (master plan), `e4c27d7` (`08_BAT`), pushati su GitHub.
- Lista ATTIVE / ESEGUITE / TODO e regola sui menu (sezione 5, `MSYS_MENU.js`): commit `49a201e` e `ba0761d`, pushati.
- Backup automatico prima del pull (`STRUMENTI\AGGIORNA_TUTTO.ps1`): commit `ba0761d`, pushato; da provare in ufficio.
- Log nel livello 20 (`20_LOG\`) e registro `NAVIGATORE_LOG.txt`: commit `49a201e` e `e4c27d7`, pushati.
- Copia integrale da GitHub (comando 04, `STRUMENTI\COPIA_DA_GITHUB.ps1`): provata il 10/12/2026 in `MSYS_COPIA_2026_12_10_213135`, 23 repository con `.git`, 0 errori. Commit `ba0761d`, pushato. Lo scambio non è ancora fatto.
- Voce `Z` del navigatore di servizio: copia da GitHub accanto a MSYS, senza il blocco dentro MSYS: commit `72e4fa0` (radice), `a1bd7c4` (master plan), `bc050d2` (`08_BAT`), pushati su GitHub.
