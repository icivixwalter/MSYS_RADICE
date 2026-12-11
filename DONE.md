# DONE - attivita' eseguite (MSYS)

Elenco delle attivita' gia' completate. Le attivita' in corso e da fare sono in `TODO.md`. La stessa lista e' in `CLAUDE.md`, sezione 4: i file devono restare uguali.

Aggiornato: 2026-12-11

## ESEGUITE (DONE)

- Recupero del navigatore unico (11/12/2026): il comando 02 PULL delle 17:34 aveva spostato i commit locali non pushati nel ramo `backup_2026_12_11_173443` e riportato `main` a GitHub, cioè alla vecchia `Z` di N02. `main` riportato sul ramo con fast-forward (radice, master plan, `05_HASH`, `08_BAT`); le modifiche non committate rimesse com'erano; le pagine `.html` rigenerate dopo il pull messe in `stash` nel master plan. Nuova prova reale della `Z` a casa: 23 repository, 0 errori, 1 minuto e 13 secondi. Confronto file per file con la MSYS originale: 864 file identici, 128 diversi solo per il fine riga, 34 diversi tutti per lavoro non ancora su GitHub; mancano i file esclusi per regola, più il livello 01, alcuni `.mdb` e tre file della radice (TODO 2-4). Committato l'11/12/2026 (commit «Navigatore unico recuperato dopo il PULL...»), push da fare con `SI`.
- Navigatore: log ben distinto per ogni opzione (cartella `20_LOG\NAVIGATORE\NAV_<lettera>_<NOME>\`, un file per esecuzione con data e ora, intestazione, passi, output, riepilogo, esito; si apre da solo alla fine), righe STATO ed ESITO a schermo con passo e tempo, barra di avanzamento; commit e push con anteprima e `SI` chiesto dal navigatore (`AGGIORNA_TUTTO.ps1`, parametro `-Conferma`); collaudo e profili lanciano direttamente gli script, senza `pause`. `RICOSTRUISCI_LIVELLI.ps1` scrive una riga per repository. Prova con input simulato: `L`, `G` `T`, `G` `U` (anteprima, poi annullato), `Z` (annullata). Prova reale della `Z` a casa: `MSYS_NUOVA` con 23 repository, 0 errori, uguale a GitHub. Committato l'11/12/2026 con il recupero, push da fare con `SI`.
- Menu del master plan: tendina dei menu completi accanto al campo di ricerca (`STRUMENTI\menu_msys.py`, regola in sezione 5); prova in Edge senza finestra: 43 voci, scelta DF14, ricerca dentro il menu scelto, ritorno a tutti i menu. Committato l'11/12/2026 con il recupero, push da fare con `SI`.
- Navigatore unico: N02 accorpato in N01 (PowerShell dentro il `.bat`), voce `Z` che crea `MSYS_NUOVA` vuota e la riempie da GitHub, senza script separati. Eliminati: `08_BAT\NAVIGATORE_N02_DI_SERVIZIO.bat`, `NAVIGATORE_N01_PRINCIPALE.ps1`, `MSYS_SELETTORE.ps1`, `MSYS_RICOSTRUISCI_DA_ZERO.bat`, `STRUMENTI\COPIA_DA_GITHUB.ps1`; voce 04 tolta da `MSYS_COMANDI.txt`. Prova a casa: menu fuori e dentro MSYS con input simulato. Commit locali `b3b5bcd` (radice), `893e5bc` (master plan), `9eaa780` (`08_BAT`), non ancora pushati (recuperati dal ramo `backup_2026_12_11_173443`).
- Navigatore PowerShell, passo 1 (menu C con selettore a frecce, voce L, avviso Git): commit locale `e8c1d17`.
- Inventario librerie `07_DLL\LIBRERIE.txt`: pubblicato su GitHub, commit `061b0b8`.
- Regole sulle librerie in CLAUDE.md, sezione 4, e master plan del livello `07_DLL`: commit `afc968e` (radice) e `63f63eb` (master plan).
- Navigatori N01 PRINCIPALE e N02 DI SERVIZIO, aiuto `A`, voce `L` a schermata: commit `49a201e` (radice), `ba0761d` (master plan), `e4c27d7` (`08_BAT`), pushati su GitHub.
- Lista ATTIVE / ESEGUITE / TODO e regola sui menu (sezione 5, `MSYS_MENU.js`): commit `49a201e` e `ba0761d`, pushati.
- Backup automatico prima del pull (`STRUMENTI\AGGIORNA_TUTTO.ps1`): commit `ba0761d`, pushato; da provare in ufficio.
- Log nel livello 20 (`20_LOG\`) e registro `NAVIGATORE_LOG.txt`: commit `49a201e` e `e4c27d7`, pushati.
- Copia integrale da GitHub (comando 04, `STRUMENTI\COPIA_DA_GITHUB.ps1`): provata il 10/12/2026 in `MSYS_COPIA_2026_12_10_213135`, 23 repository con `.git`, 0 errori. Commit `ba0761d`, pushato. Lo scambio non è ancora fatto.
- Voce `Z` del navigatore di servizio: copia da GitHub accanto a MSYS, senza il blocco dentro MSYS: commit `72e4fa0` (radice), `a1bd7c4` (master plan), `bc050d2` (`08_BAT`), pushati su GitHub.
