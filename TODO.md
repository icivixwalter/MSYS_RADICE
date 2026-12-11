# TODO - da cui riprendere il lavoro (MSYS)

Punto di ripartenza. Va letto per primo all'inizio di ogni sessione. Le attivita' gia' completate sono in `DONE.md`. La stessa lista e' in `CLAUDE.md`, sezione 4: i file devono restare uguali.

Aggiornato: 2026-12-11

## ATTIVE (in corso)

- Prova in ufficio del navigatore unico: `NAVIGATORE_N01_PRINCIPALE.bat` fuori da MSYS (`PROGETTI_MDB`), voce `Z`, che crea `MSYS_NUOVA`; poi dentro `MSYS_NUOVA` le voci `L` e `C`. Esito da riportare a casa.

## TODO (in ordine)

1. Commit locale del navigatore unico e delle eliminazioni (radice, master plan, `08_BAT`) dopo la prova in ufficio; push su GitHub solo con `SI`.
2. Scambio MSYS con la copia da GitHub (regola in CLAUDE.md, sezione 4): da costruire, con i controlli prima dello scambio e la rinomina `MSYS_OLD_<data-ora>` e `MSYS_NUOVA` -> `MSYS`.
3. Verifica dei collegamenti con la tabella numerata (primo passo proposto: solo verifica, senza ricostruzione automatica).
4. Scrivere `07_DLL\RIPARA_LIBRERIE.bat`, in modalità di controllo per default.
5. Riparare il riferimento rotto `dao360.dll` e verificare le 8 librerie `DA_VERIFICARE`.
6. Ripetere l'inventario `07_DLL` in ufficio e confrontare i risultati.
7. Riallineare i database che usano `DF14\DLL_LIBRERIE` (Office 2007) a Office 16.
8. Aggiungere al navigatore la voce di controllo librerie (ancora mancante).
9. Decidere se tenere `MSYS_GESTIONE_ATTIVITA - Copia.bat` nella cartella MSYS (copia di prova, da cancellare a mano se non serve).
10. Verificare che ogni menu master e sottomenu di progetto sia nella mappa dei microprogetti (sezione 04 del master plan) e quindi nel menu `MSYS_MENU.js`; provare il campo di ricerca del menu.
