# TODO - da cui riprendere il lavoro (MSYS)

Punto di ripartenza. Va letto per primo all'inizio di ogni sessione. Le attivita' gia' completate sono in `DONE.md`. La stessa lista e' in `CLAUDE.md`, sezione 4: i file devono restare uguali.

Aggiornato: 2026-12-11

## ATTIVE (in corso)

- Prova in ufficio della ricostruzione da zero (CLAUDE.md, sezione 4, passi 1-6): navigatore in `PROGETTI_MDB`, voce `Z`, scambio `MSYS` -> `MSYS_OLD` e `MSYS_NUOVA` -> `MSYS`, copia dei `.mdb`, collaudo. Esito da riportare a casa. Prima serve il push (TODO 1): in ufficio la `Z` prende da GitHub.

## TODO (in ordine)

1. Push su GitHub con `SI` dei commit del navigatore unico (radice, master plan, `05_HASH`, `08_BAT`). Finché non è fatto, il comando 02 PULL sposta di nuovo il lavoro in un ramo `backup_` e la `Z`, anche in ufficio, ricostruisce il navigatore vecchio. Dopo il push: `MSYS_NUOVA` nel cestino a mano, `Z` di nuovo e confronto file per file con la MSYS originale (prova superata se restano solo le differenze previste dalle regole).
2. Livello 01 (`01_FORM_MASTER\MSys_DEF_FORM_MASTER`) senza repository: la `Z` non lo ricostruisce. Mancano 40 file di codice e di progetto (tra cui `OBJECT\CLASSI\*.cls`, bat `git_*` e `Zip_*`, README) e `Msys_DEF_FORM_MASTER.mdb`. Creare il repository su GitHub e aggiungerlo alla mappa.
3. Database `.mdb` trattati in due modi: in 36 microprogetti sono su GitHub (contro la regola 2.1, punto 4); in TB40 sono esclusi solo con `.git/info/exclude`, che non va su GitHub. Decidere una regola sola e applicarla con il `.gitignore` di ogni microprogetto.
4. Radice: il `.gitignore` esclude tutto tranne i file elencati, quindi la `Z` non riporta `A___...A.txt`, `Z___...Z.txt` e `Project_MSYS_PROJECT.sublime-project` (la sezione 7 vuole i progetti Sublime su GitHub). Aggiungerli all'elenco.
5. Comando 02 PULL a casa: con commit non pushati, prima di spostarli nel ramo `backup_` e riportare `main` a GitHub deve avvisare e chiedere SI (sezione 6). La `Z` deve avvisare se la MSYS in uso ha lavoro non ancora su GitHub.
6. Valutare una voce del navigatore che copia i `.mdb` da `MSYS_OLD` nella nuova MSYS (stessi percorsi, senza sovrascrivere), per il passo 4 della ricostruzione.
7. Verifica dei collegamenti con la tabella numerata (primo passo proposto: solo verifica, senza ricostruzione automatica).
8. Scrivere `07_DLL\RIPARA_LIBRERIE.bat`, in modalità di controllo per default.
9. Riparare il riferimento rotto `dao360.dll` e verificare le 8 librerie `DA_VERIFICARE`.
10. Ripetere l'inventario `07_DLL` in ufficio e confrontare i risultati.
11. Riallineare i database che usano `DF14\DLL_LIBRERIE` (Office 2007) a Office 16.
12. Aggiungere al navigatore la voce di controllo librerie (ancora mancante).
13. Decidere se tenere `MSYS_GESTIONE_ATTIVITA - Copia.bat` nella cartella MSYS (copia di prova, da cancellare a mano se non serve).
14. Verificare che ogni menu master e sottomenu di progetto sia nella mappa dei microprogetti (sezione 04 del master plan) e quindi nel menu `MSYS_MENU.js`; provare il campo di ricerca del menu.
15. Schema dei nomi v2 (CLAUDE.md, sezione 2.6): decidere i punti aperti della 2.6.8, poi approvare e seguire il piano della 2.6.9.
