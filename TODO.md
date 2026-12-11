# TODO - da cui riprendere il lavoro (MSYS)

Punto di ripartenza. Va letto per primo all'inizio di ogni sessione. Le attivita' gia' completate sono in `DONE.md`. La stessa lista e' in `CLAUDE.md`, sezione 4: i file devono restare uguali.

Aggiornato: 2026-12-10

## ATTIVE (in corso)

- Prova a mano del navigatore principale `NAVIGATORE_N01_PRINCIPALE.bat`: avvio, voce A, voce L, selettore C con le frecce, comando 01, voce V, navigatore di servizio da `08_BAT`. Poi controllo del registro `20_LOG\NAVIGATORE_LOG.txt` (righe AVVIO, VOCE, COMANDO, FINE, USCITA). In attesa dell'esito della prova.

## TODO (in ordine)

1. Dopo la prova: commit locale di radice (N01, `.gitignore`, CLAUDE.md, DONE.md, TODO.md), di `08_BAT` (copia N02) e del master plan (`MASTER_PLAN`).
2. Push su GitHub, solo dopo conferma dell'utente.
3. Migrare nel navigatore principale le voci M, G, S, R, I e Z dal servizio (passo 2).
4. Scambio MSYS con la copia da GitHub (regola in CLAUDE.md, sezione 4): da costruire, con i controlli prima dello scambio e la rinomina `MSYS_OLD_<data-ora>` e `MSYS_COPIA_<data-ora>` -> `MSYS`.
5. Verifica dei collegamenti con la tabella numerata (primo passo proposto: solo verifica, senza ricostruzione automatica).
6. Scrivere `07_DLL\RIPARA_LIBRERIE.bat`, in modalita' di controllo per default.
7. Riparare il riferimento rotto `dao360.dll` e verificare le 8 librerie `DA_VERIFICARE`.
8. Ripetere l'inventario `07_DLL` in ufficio e confrontare i risultati.
9. Riallineare i database che usano `DF14\DLL_LIBRERIE` (Office 2007) a Office 16.
10. Aggiungere al navigatore la voce di controllo librerie (ancora mancante).
11. Decidere se tenere `MSYS_GESTIONE_ATTIVITA - Copia.bat` nella cartella MSYS (copia di prova, da cancellare a mano se non serve).
12. Verificare che ogni menu master e sottomenu di progetto sia nella mappa dei microprogetti (sezione 04 del master plan) e quindi nel menu `MSYS_MENU.js`; provare il campo di ricerca del menu.