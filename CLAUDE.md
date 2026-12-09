# MSYS - regole per chi modifica il progetto (anche Claude)

Queste regole valgono per ogni modifica: codice Access, bat, script, master plan e regole.
Il dettaglio sta nel master plan (`00_PROGETTO_MASTER_PLAN\MSys_DEF_MSYS_PROJECT\MASTER_PLAN\`): sezione 02b di `MSYS_00_MASTER_PLAN.md`, `MSYS_00_REGOLE_CODIFICA.md`, `MSYS_06_OPERAZIONI_COLLETTIVE.md`, sezione 00b NAVIGATORE. Qui ci sono le regole da rispettare sempre.

## 1. Solo a 64 bit

- Office è a 64 bit, sia a casa sia in ufficio. Si lavora e si collauda solo a 64 bit.
- Ogni `Declare` verso le API di Windows ha `PtrSafe`. Senza, la compilazione di **tutto** il database fallisce.
- Handle e puntatori (hWnd, hFile, VarPtr...) sono `LongPtr`, anche nelle variabili che li contengono.
- Il ramo `#If VBA7` / `#Win64` è quello compilato. Il ramo `#Else` (32 bit) non si scrive, non si modifica e non si testa.
- Il collaudo (`M` poi `C`) non prova il 32 bit. Un `Declare` senza `PtrSafe` fuori dai blocchi `#If` è codice a 32 bit puro: il database viene **escluso** dalla compilazione e segnalato a parte in `MSYS_03_COLLAUDO`.

## 2. Nomi e struttura (regole d'oro)

1. Ogni oggetto appartiene a un progetto e a un microprogetto: il nome lo dice sempre.
2. Un solo schema di nome: `<PROGETTO>_<MICRO>_T<NN><TIPO>_<RUOLO><NN>_<NOME>`, massimo 64 caratteri. Esempio: `MSY_TB30_T01FRM_M01_LAVORI`.
3. Tabelle: `Msys_<MICRO>_Tbl<NN>_<NOME>`.
4. Il codice vive in testo dentro `OBJECT\` (solo `.cls .bas .frm .md .bat .ps1`). `.mdb`, `LOGS\`, `BACKUP_*` e `.ldb` restano fuori dal versionamento e dall'hash.
5. Ogni oggetto ha la Description: nome esteso e attività.
6. Le dipendenze vanno in una sola direzione (R2); i dati si collegano, il codice si trasferisce (R3).
7. Niente date o `_OLD` nei nomi degli oggetti in uso: le versioni stanno in git.

## 3. Navigatore e salvataggi

- Il navigatore `MSYS_GESTIONE_ATTIVITA.bat` sta fuori da MSYS (in `PROGETTI_MDB` o in una cartella di prova). Dentro MSYS la voce `Z` si blocca.
- `Z` ricostruisce sempre `C:\CASA\LINGUAGGI\ACCESS\PROGETTI_MDB\MSYS`. Prima l'utente rinomina a mano la MSYS originale in `MSYS2` e crea una MSYS vuota. `Z` non rinomina nulla.
- Non si cancella mai. I salvataggi aggiungono archivi con progressivo; la vecchia cartella si manda nel cestino solo a mano.
- Access chiuso prima di collaudo e salvataggi.

## 4. Master plan e file generati

- Dopo ogni modifica al master plan si rigenerano le pagine con `STRUMENTI\genera_master_plan.py`. `.md` e `.html` restano allineati.
- Non si modificano a mano i file generati: `MSYS_0*.html`, `MSYS_01_INVENTARIO.md`, `MSYS_03_COLLAUDO.md`, `MSYS_09_GITHUB.md`.

## 5. Git

- Nessun commit e nessun push senza richiesta esplicita dell'utente.
- Prima di ogni modifica si controlla lo stato (`git status`) e si dice all'utente cosa cambia.
