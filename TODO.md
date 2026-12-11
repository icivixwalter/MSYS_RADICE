# TODO - da cui riprendere il lavoro (MSYS)

Punto di ripartenza. Va letto per primo all'inizio di ogni sessione. Le attivita' gia' completate sono in `DONE.md`. La stessa lista e' in `CLAUDE.md`, sezione 4: i file devono restare uguali.

Aggiornato: 2026-12-11

## ATTIVE (in corso)

- Prova a mano del navigatore principale `NAVIGATORE_N01_PRINCIPALE.bat`: avvio, voce A, voce L, selettore C con le frecce, comando 01, voce V, navigatore di servizio da `08_BAT`. Poi controllo del registro `20_LOG\NAVIGATORE_LOG.txt`. Prova in corso in ufficio dopo `git pull`.

## TODO (in ordine)

2. Migrare nel navigatore principale le voci M, G, S, R, I e Z dal servizio (passo 2).
3. Scambio MSYS con la copia da GitHub (regola in CLAUDE.md, sezione 4): da costruire, con i controlli prima dello scambio e la rinomina `MSYS_OLD_<data-ora>` e `MSYS_COPIA_<data-ora>` -> `MSYS`.
4. Verifica dei collegamenti con la tabella numerata (primo passo proposto: solo verifica, senza ricostruzione automatica).
5. Scrivere `07_DLL\RIPARA_LIBRERIE.bat`, in modalità di controllo per default.
6. Riparare il riferimento rotto `dao360.dll` e verificare le 8 librerie `DA_VERIFICARE`.
7. Ripetere l'inventario `07_DLL` in ufficio e confrontare i risultati.
8. Riallineare i database che usano `DF14\DLL_LIBRERIE` (Office 2007) a Office 16.
9. Aggiungere al navigatore la voce di controllo librerie (ancora mancante).
10. Decidere se tenere `MSYS_GESTIONE_ATTIVITA - Copia.bat` nella cartella MSYS (copia di prova, da cancellare a mano se non serve).
11. Verificare che ogni menu master e sottomenu di progetto sia nella mappa dei microprogetti (sezione 04 del master plan) e quindi nel menu `MSYS_MENU.js`; provare il campo di ricerca del menu.
