# MSYS - regole di programmazione (CLAUDE.md)

Questo file è l'**unica definizione** delle regole di MSYS. Valgono per tutti i microprogetti (DFxx, TBxx, UTxx, DEF e progetti cliente) e per ogni modifica: codice Access, bat, script, master plan, hash e git.
Il master plan non contiene regole: mostra questo file come pagina navigabile, nel menu **REGOLE DI PROGRAMMAZIONE**. Prima di ogni modifica si leggono le sezioni che la riguardano, e la lista di controllo della sezione 8.

## 0. Indice e parole chiave

Per trovare subito una regola: scrivi una delle parole della colonna **Parole chiave** nel campo di ricerca del menu (per esempio `regole claude`, `claude`, `regole di programmazione`, `R6`, `64 bit`, `hash`).

| Argomento | Parole chiave | Sezione |
|---|---|---|
| Solo a 64 bit | 64 bit, PtrSafe, LongPtr, VBA7, Win64, 32 bit, collaudo | [1](#1-solo-a-64-bit) |
| Nomi e struttura | nomi, schema, tabelle, Tbl, codici, DF, TB, UT, filtri, Description, 64 caratteri, quattro codici, albero, master, detail, Qry, estrazione | [2](#2-nomi-codici-e-struttura) |
| Codice in testo e hash | hash, manifest, OBJECT, mdb, sublime, testo, fine riga | [3](#3-codice-in-testo-e-hash) |
| Navigatore principale: opzioni e uso | navigatore principale, opzioni, voci, menu del navigatore, C, L, M, G, S, R, A, uso, ufficio, casa, log delle funzioni, riga di stato, esito | [4](#navigatore-principale-opzioni-e-uso) |
| Navigatore e salvataggi | navigatore, Z, ricostruzione, recovery, MSYS_NUOVA, MSYS_OLD, salvataggi, S, cestino, Access chiuso, log, 20_LOG | [4](#4-navigatore-e-salvataggi) |
| Master plan e file generati | master plan, genera_master_plan, html, generati, menu | [5](#5-master-plan-e-file-generati) |
| Git | git, commit, push, pull, SI | [6](#6-git) |
| Allineamento dopo ogni modifica | allinea, GitHub, salvataggi, hash, master plan, livelli | [7](#7-allineamento-dopo-ogni-modifica) |
| Regole generali R1-R9 | R1, R2, R3, R4, R5, R6, R7, R8, R9, proprietario, dipendenze, servizi, operazioni collettive | [8](#8-regole-generali-r1-r9) |
| Esempi di costruzione | esempio, DF14, query, form, sottoform, report | [9](#9-esempi-di-costruzione-microprogetto-msys-df14) |
| Salvataggi di .git e .gitignore | .git, gitignore, metadati, AA_SALVATAGGI | [10](#10-salvataggi-di-git-e-gitignore) |
| Indice finale | indice, alfabetico, sommario, sommario gerarchico | [11](#11-indice-delle-regole-generato) |

## 1. Solo a 64 bit

- Office è a 64 bit, sia a casa sia in ufficio. Si lavora e si collauda solo a 64 bit.
- Ogni `Declare` verso le API di Windows ha `PtrSafe`. Senza, la compilazione di **tutto** il database fallisce.
- Handle e puntatori (hWnd, hFile, VarPtr...) sono `LongPtr`, anche nelle variabili che li contengono.
- Il ramo `#If VBA7` / `#Win64` è quello compilato. Il ramo `#Else` (32 bit) non si scrive, non si modifica e non si testa.
- Il collaudo (`M` poi `C`) non prova il 32 bit. Un `Declare` senza `PtrSafe` fuori dai blocchi `#If` è codice a 32 bit puro: il database viene **escluso** dalla compilazione e segnalato a parte in `MSYS_03_COLLAUDO`.

## 2. Nomi, codici e struttura

### 2.1 Regole d'oro

1. Ogni oggetto appartiene a un progetto e a un microprogetto: il nome lo dice sempre.
2. Un solo schema di nome: `<PROGETTO>_<MICRO>_T<NN><TIPO>_<RUOLO><NN>_<NOME>`, massimo 64 caratteri.
3. Tabelle: `Msys_<MICRO>_Tbl<NN>_<NOME>`.
4. Il codice vive in testo dentro `OBJECT\` (solo `.cls .bas .frm .md .bat .ps1`). `.mdb`, `LOGS\`, `BACKUP_*` e `.ldb` restano fuori dal versionamento e dall'hash.
5. Ogni oggetto ha la Description: nome esteso e attività.
6. Le dipendenze vanno in una sola direzione (R2); i dati si collegano, il codice si trasferisce (R3).
7. Niente date o `_OLD` nei nomi degli oggetti in uso: le versioni stanno in git.

### 2.2 Progetto e microprogetto

Ogni progetto ha un **codice di progetto** e ogni microprogetto un **codice di microprogetto**.

| Campo | Esempi | Dove si definisce |
|---|---|---|
| Progetto (`PROGETTO`) | `MSY`, `LLP`, `CND` | tabella `DFxx` dei codici progetto |
| Microprogetto (`MICRO`) | `DF14`, `TB30`, `UT01` | nome della cartella di livello 2 |

Codici riservati di microprogetto:

| Codice | Uso |
|---|---|
| `DFxx` | definizione: valori (dizionari) usati nei campi dei `TBxx`; è anche il modello da ricopiare con i bat |
| `TBxx` | archivio di dati. Numero progressivo e univoco, non necessariamente sequenziale (TB10, TB28, TB30 sono validi). Nome significativo |
| `UTxx` | utilità riusabili (es. ridimensionamento form, classi di servizio). Non sono dati |
| `DEF` | modello di riferimento per tutti i progetti: solo form master e modelli da copiare |

### 2.3 Schema del nome

`<PROGETTO>_<MICRO>_T<NN><TIPO>_<RUOLO><NN>_<NOME>`

| Parte | Significato | Esempio |
|---|---|---|
| `PROGETTO` | progetto proprietario | `MSY` |
| `MICRO` | microprogetto | `TB30` |
| `T<NN>` | tabella di riferimento (2 cifre) | `T01` |
| `TIPO` | tipo oggetto (3 lettere, maiuscolo) | `SEL`, `FRM` |
| `RUOLO` | ruolo nella gerarchia (1 lettera) | `M`, `S`, `G` |
| `NN` | progressivo a due cifre | `01` |
| `NOME` | breve, maiuscolo, parole separate da `_` | `LAVORI` |

Ruoli:

| Ruolo | Significato | Usato per |
|---|---|---|
| `M` | master (oggetto principale) | form, report |
| `S` | sottoggetto (sottoform, sotto-report) | form, report |
| `G` | generico, senza gerarchia | query, moduli, classi |

Tipi:

| Tipo | Oggetto | Ruolo tipico |
|---|---|---|
| `SEL` | query di selezione | `G` |
| `UPD` | query di aggiornamento | `G` |
| `DEL` | query di cancellazione | `G` |
| `INS` | query di inserimento | `G` |
| `FRM` | form | `M` o `S` |
| `RPT` | report | `M` o `S` |
| `MDL` | modulo standard | `G` |
| `CLS` | classe | `G` |

Esempi:

| Oggetto | Nome |
|---|---|
| tabella 1 di TB30 | `Msys_TB30_Tbl01_MASTER` |
| query di selezione generica sulla tabella 1 | `MSY_TB30_T01SEL_G01_MASTER` |
| form master della tabella 1 | `MSY_TB30_T01FRM_M01_LAVORI` |
| sottoform della master | `MSY_TB30_T01FRM_S01_ELENCO` |
| seconda sottoform | `MSY_TB30_T01FRM_S02_DETTAGLIO` |
| report master | `MSY_TB30_T01RPT_M01_STAMPA` |
| sotto-report | `MSY_TB30_T01RPT_S01_RIGHE` |
| modulo di servizio | `MSY_TB30_T01MDL_G01_CONTROLLO` |
| classe | `MSY_UT02_T01CLS_G01_FILE` |

Filtri che il nome permette:

| Filtro | Estrae |
|---|---|
| `MSY_*` | tutto il progetto MSYS |
| `MSY_TB30_*` | tutto il microprogetto TB30 |
| `*_T01*` | tutto ciò che è collegato alla tabella 1, di qualunque progetto |
| `*_T01SEL*` | tutte le select della tabella 1 |
| `MSY_*_T01FRM_M*` | le form master della tabella 1 di MSYS |

Regole aggiuntive:
- Il nome completo non supera **64 caratteri** (limite di Access). Il significato lungo va nella Description.
- Ogni oggetto deve avere una Description: nome esteso e attività.
- Il master plan del microprogetto si genera da uno script che legge i database: non si scrive a mano.
- Gli oggetti già esistenti si rinominano solo quando vengono toccati, con una tabella di corrispondenza, per non rompere riferimenti e catalogo `Msys_TB99_LINK`.

### 2.4 Tabelle

- Nome: `Msys_<MICRO>_Tbl<NN>_<NOME>`.
- Numerazione progressiva dentro il microprogetto.
- Tabelle di supporto per un flusso di lavoro hanno nomi espliciti (`MASTER`, `OBJECT_MAPP`, `TMP`).
- Il numero di tabella (`T<NN>`) negli altri oggetti si riferisce a questa `Tbl<NN>`.

### 2.5 Flusso di lavoro

```
DFxx (valori di definizione)
   │  alimentano i campi
   ▼
TBxx (archivi di dati)        ← tabelle Tbl, con codice progressivo univoco
   │  collegate tramite
   ▼
Msys_TB99_LINK (catalogo)
   │
   ▼
Oggetti di servizio: T01SEL, T01FRM, T01RPT, T01MDL, T01CLS
   │  nome completo: PROGETTO_MICRO_T<NN>TIPO_RUOLO<NN>_NOME
   ▼
Codice puro in OBJECT\  ──►  hash di confronto in 05_HASH  ──►  GitHub
```

### 2.6 Schema dei nomi v2 (proposta, da approvare)

> **Stato: proposta dell'11/12/2026, non ancora in vigore.** Finché le decisioni aperte (2.6.8) non sono prese, vale lo schema della sezione 2.3. Quando la proposta è approvata, sostituisce la 2.3 e gli esempi della sezione 9.

#### 2.6.1 I quattro codici

`<PROGETTO>_<ARCHIVIO>_<TIPO>_<ALBERO>_<NOME>`

| N. | Codice | Forma | Cosa dice | Esempi |
|---|---|---|---|---|
| 1 | **PROGETTO** | 3-4 lettere maiuscole | a quale progetto appartiene l'oggetto | `MSY` = MSYS, `LTT` = lotti, `LLPP` = lavori pubblici, `CDM` = condominio |
| 2 | **ARCHIVIO** | 2 lettere + 2 cifre | da quale archivio prende i dati | `DF01` tabella di definizioni, `TB03` archivio di dati, `UT01` utilità |
| 3 | **TIPO** | 3 lettere; le query 3 + 3 | che oggetto Access è | `Tbl`, `QrySlc`, `QryDlt`, `Frm`, `Rpt`, `Mdl`, `Cls` |
| 4 | **ALBERO** | da 1 a 5 cifre, oppure `G` + 2 cifre | il posto nella gerarchia master/detail | `1` master, `11` detail, `111` sotto-detail; `G01` oggetto indipendente |
| | NOME | maiuscolo, parole separate da `_` | cosa fa l'oggetto | `ARCHIVIO_GESTIONI` |

Esempi: `LLPP_TB03_QrySlc_1_ARCHIVIO_GESTIONI` (36 caratteri), `LLPP_TB03_QryDlt_G01_CANCELLA_ARCHIVIO_GESTIONI` (47), `LLPP_TB03_Frm_121_RATE` (22), `LTT_TB01_Tbl01_ARCHIVIO_LOTTO` (29), `LLPP_DF02_Tbl01_TIPI_LAVORO` (27), `CDM_TB01_Tbl01_MASTRO` (21), `MSY_UT02_Cls_G01_FILE` (21).

Le tabelle non hanno il codice ALBERO: al suo posto il TIPO porta il numero della tabella dentro l'archivio (`Tbl01`, `Tbl02`).

#### 2.6.2 Codice TIPO

| Codice | Oggetto Access |
|---|---|
| `Tbl<NN>` | tabella (numero della tabella nell'archivio) |
| `QrySlc` | query di selezione |
| `QryUpd` | query di aggiornamento |
| `QryIns` | query di accodamento (inserimento) |
| `QryDlt` | query di eliminazione |
| `QryCrs` | query a campi incrociati |
| `QryMkt` | query di creazione tabella |
| `QryUni` | query di unione |
| `QryPas` | query pass-through |
| `Frm` | maschera (form) |
| `Rpt` | report |
| `Mdl` | modulo standard |
| `Cls` | modulo di classe |
| `Mcr` | macro |

L'elenco è chiuso: un codice nuovo si aggiunge qui prima di usarlo. Access non distingue maiuscole e minuscole nei nomi: i codici devono differire per le lettere, non per le maiuscole.

#### 2.6.3 Codice ALBERO: master e detail fino a 5 livelli

Ogni cifra è un livello: il numero di cifre dice il livello, le cifre dicono la famiglia.

```
LLPP_TB03_Frm_1_GESTIONI             livello 1: master 1
LLPP_TB03_Frm_11_ELENCO_LAVORI       livello 2: primo detail del master 1
LLPP_TB03_Frm_12_PAGAMENTI           livello 2: secondo detail del master 1
LLPP_TB03_Frm_121_RATE               livello 3: detail di 12
LLPP_TB03_Frm_2_STAMPE               livello 1: master 2, famiglia separata
```

- Ogni gerarchia parte dal livello 1. Al massimo 9 master per tipo e archivio, 9 detail per ogni oggetto, 5 livelli.
- Un oggetto senza gerarchia (query di servizio, moduli, classi) usa `G` + progressivo: `LLPP_TB03_QrySlc_G01_...`. Moduli e classi sono sempre `G`.
- La query che alimenta una form o un report prende lo stesso codice ALBERO dell'oggetto che alimenta: così la famiglia `1` estrae insieme form, sottoform e le loro query.

Perché non `01`, `02`: con due cifre progressive non si sa di quale master è figlio un detail, e due master della stessa tabella avrebbero lo stesso `01`. Con il codice ad albero il prefisso dice la famiglia.

#### 2.6.4 Estrazione con i filtri di Access

| Cosa estrarre | Filtro (`LIKE` di Access) |
|---|---|
| tutti gli oggetti dei lavori pubblici | `LLPP_*` |
| tutto l'archivio TB03 | `LLPP_TB03_*` |
| le query di selezione di TB03 | `LLPP_TB03_QrySlc_*` |
| le query di eliminazione di TB03 | `LLPP_TB03_QryDlt_*` |
| la famiglia del master 1, tutti i livelli | `LLPP_TB03_QrySlc_1*` |
| solo il livello 1 e 2 della famiglia 1 | `LLPP_TB03_QrySlc_1_*` e `LLPP_TB03_QrySlc_1?_*` |
| tutte le form master dei lavori pubblici | `LLPP_*_Frm_?_*` |
| gli oggetti indipendenti di TB03 | `LLPP_TB03_*_G*` |

Attenzione ai caratteri jolly: in Access con DAO (ANSI-89) i jolly sono `*` e `?`, e `_` è un carattere normale. Con ADO o in modalità ANSI-92 invece `_` e `%` sono jolly: lì il trattino basso si scrive `[_]`. Il servizio di estrazione deve quindi leggere i quattro codici dividendo il nome sul `_`, non solo con `LIKE`, anche perché un NOME può contenere cifre (per esempio `_12_MESI`).

#### 2.6.5 Il limite dei 64 caratteri

La parte fissa occupa al massimo 23 caratteri: PROGETTO 4 + ARCHIVIO 4 + TIPO 6 + ALBERO 5 + 4 separatori. Per il NOME restano 41 caratteri; si consiglia di stare entro 30. Il significato lungo va nella Description, obbligatoria per ogni oggetto.

#### 2.6.6 Eccezioni

- Nomi imposti da Access: le macro `AutoExec` e `AutoKeys`, la tabella `USysRibbons`. Restano come sono.
- Access riserva i prefissi `MSys` e `USys` ai propri oggetti di sistema. I nuovi oggetti non iniziano con `Msys_`: le tabelle oggi chiamate `Msys_<MICRO>_Tbl<NN>` diventano `MSY_<MICRO>_Tbl<NN>`.
- Le tabelle collegate hanno nel front-end lo stesso nome che hanno nel back-end.
- Oggetti di prova: prefisso `ZZ_`, mai nella versione consegnata. Nessun oggetto `Copia di ...`.

#### 2.6.7 Suggerimenti su aspetti che possono sfuggire

1. **Correzione automatica dei nomi** (Opzioni, Database corrente): va disattivata prima di rinominare. Corregge solo una parte dei riferimenti e rallenta il database.
2. **Riferimenti scritti come testo**: `DoCmd.OpenForm "..."`, `DLookup`, l'SQL dentro `RecordSource`, le macro, il `SourceObject` delle sottoform e dei sotto-report. Prima di rinominare si cercano nei file di `OBJECT\` e si registrano nella tabella di corrispondenza.
3. **Controllo sottoform**: il controllo nella form master ha un nome diverso dalla form che contiene. Proposta: `Sfr_` + codice ALBERO (per esempio `Sfr_11`).
4. **Codici in una tabella di definizione**: codici progetto, tipi e sottotipi stanno in una tabella `DF` (fonte unica), usata dal controllo dei nomi e dal servizio di estrazione.
5. **Controllo automatico dei nomi nel collaudo** (`M` poi `C`): schema, lunghezza e Description; gli oggetti fuori regola compaiono in `MSYS_03_COLLAUDO`.
6. **Numeri sempre a due cifre**: `TB03`, non `TB3`, così l'ordine alfabetico è anche l'ordine numerico.
7. **Caratteri vietati**: niente spazi, accenti, `-`, `.`, `!`, `[`, `]`, `` ` ``. Il punto e il punto esclamativo Access non li accetta; il trattino obbliga alle parentesi quadre nell'SQL.
8. **Nomi dei campi**: questa regola copre gli oggetti, non i campi delle tabelle. Una regola per i campi va decisa a parte.

#### 2.6.8 Decisioni aperte (da prendere prima dell'approvazione)

1. Codici progetto: `LLPP` e `CDM` (proposta) oppure `LLP` e `CND` (sezione 2.2)? Lunghezza libera 3-4 lettere o fissa?
2. `TBxx` è l'archivio, cioè il database del microprogetto con più tabelle (`Tbl01`, `Tbl02`), oppure una sola tabella? Proposta: l'archivio.
3. Codice ALBERO a una cifra per livello (`1`, `11`, `111`) al posto di `01`, `02`.
4. Le tabelle passano da `Msys_` a `MSY_`.
5. Elenco chiuso dei sottotipi di query (2.6.2).

#### 2.6.9 Piano di programmazione

1. Decisioni aperte (2.6.8): le prende l'utente.
2. La 2.6 approvata sostituisce la 2.3; si aggiornano gli esempi della sezione 9 e il richiamo nel master plan (pagina Albero, livello 4).
3. Tabella di definizione dei codici (progetto, tipo, sottotipo) in un microprogetto `DF`.
4. Controllo dei nomi nel collaudo (schema, lunghezza, Description), con l'elenco degli oggetti fuori regola.
5. Servizio di estrazione per codici (R8), in TB99 o TB30: legge i quattro codici e filtra.
6. Strumento di rinomina con tabella di corrispondenza e prova a vuoto; prova pilota su `DF14`; gli altri oggetti si rinominano solo quando vengono toccati (2.3).
7. Il master plan generato dei microprogetti mostra i quattro codici in colonne separate.

## 3. Codice in testo e hash

- Ogni microprogetto conserva in `OBJECT\` (e sottocartelle) solo il codice in testo: `.cls`, `.bas`, `.frm`, `.md`, `.bat`, `.ps1`.
- Restano fuori dal versionamento e dall'hash: `.mdb`, `LOGS\`, `BACKUP_*`, `.ldb`.
- Ogni microprogetto ha il suo **progetto Sublime Text** nella radice della cartella (`Project_<CARTELLA>.sublime-project`), per i readme e i file `.md` locali. Non è codice: sta fuori da `OBJECT\`.
- L'hash (`05_HASH`) è calcolato solo sui file di `OBJECT\`. Il risultato è un **manifest** (un hash per file) più un hash totale.
- I fine riga vanno normalizzati (CRLF o LF uguale) prima del calcolo.
- La cartella `05_HASH` non entra nel calcolo di se stessa.

## 4. Navigatore e salvataggi

- La voce `Z` del navigatore unico (`NAVIGATORE_N01_PRINCIPALE.bat`, radice MSYS) crea `MSYS_NUOVA` fuori dalla MSYS in uso e la riempie da GitHub: clona `MSYS_RADICE`, poi `MSys_DEF_MSYS_PROJECT`, poi lancia `STRUMENTI\RICOSTRUISCI_LIVELLI.ps1`, che clona tutti i repository della mappa. Funziona da dentro MSYS, senza blocchi: crea `MSYS_NUOVA` nella cartella sopra (`PROGETTI_MDB\MSYS_NUOVA`) e non scrive mai dentro la MSYS da cui parte. Da fuori MSYS crea `MSYS_NUOVA` accanto al navigatore. Se `MSYS_NUOVA` esiste ed è piena si rifiuta e non tocca nulla. Non rinomina e non cancella nulla.
- Non si cancella mai. I salvataggi aggiungono archivi con progressivo; la vecchia cartella si manda nel cestino solo a mano.
- Access chiuso prima di collaudo e salvataggi.
- **Log nel livello 20.** I log del navigatore (`NAVIGATORE_N01_PRINCIPALE`, unico) e delle bat e degli script di servizio che lancia (collaudo, salvataggi, rigenerazione del master plan) vanno nella cartella `20_LOG\` della radice MSYS. Nessun log si scrive in `08_BAT\` né accanto ai bat. Il registro del navigatore è `20_LOG\NAVIGATORE_LOG.txt`: una riga per evento (avvio, voce, inizio e fine di ogni funzione con l'esito, uscita), sempre in aggiunta, mai sovrascritto. **Ogni opzione del navigatore ha il suo log, ben distinto**: una cartella per opzione, `20_LOG\NAVIGATORE\NAV_<lettera>_<sotto-lettera>_<NOME>\`, e dentro un file per ogni esecuzione con data e ora nel nome (`NAV_G_P_GIT_PULL_2026-12-11_15-49-12_LOG.txt`). Il file ha un'intestazione (opzione, data, PC, versione del navigatore), ogni passo, tutto l'output dei programmi che lancia, il riepilogo dei passi riusciti e con errori e l'esito, e **si apre da solo con il Blocco note alla fine dell'opzione**. L'opzione mostra anche a schermo una **riga di stato** per ogni passo (passo in corso, tempo trascorso) e una riga finale di **esito** (OK, ANNULLATA, ERRORE). Un'opzione nuova del navigatore nasce con la sua cartella di log, le sue righe di stato e l'apertura del log alla fine. Fuori da MSYS i log vanno in `20_LOG` accanto al navigatore. I log non vanno su GitHub.
- **Ricostruzione da zero da GitHub (recovery).** Serve quando in MSYS non funziona più nulla. Il navigatore non ricostruisce mai dentro la MSYS da cui è aperto, perché un file aperto non si può scaricare su se stesso: lavora fuori, su una cartella nuova, e lo scambio si fa a mano. Procedura:
    1. avviare il navigatore. Quello dentro MSYS va bene. Se la MSYS in uso non funziona più o manca, si copia il solo `NAVIGATORE_N01_PRINCIPALE.bat` in `C:\CASA\LINGUAGGI\ACCESS\PROGETTI_MDB\` e si avvia da lì: è un file solo;
    2. voce `Z` con `SI`: crea `PROGETTI_MDB\MSYS_NUOVA` (non deve esistere, oppure deve essere vuota) e la riempie da GitHub: radice con il navigatore, master plan, tutti i repository della mappa e i livelli;
    3. a mano, con Access chiuso e nessuna finestra o terminale aperto dentro MSYS: rinominare `MSYS` in `MSYS_OLD`, poi `MSYS_NUOVA` in `MSYS`. Se `MSYS_OLD` esiste già da una prova precedente, prima va mandata nel cestino a mano;
    4. copiare da `MSYS_OLD` i database `.mdb`, nelle stesse posizioni, e se servono `06_SALVATAGGI` e `20_LOG`: GitHub non li ha;
    5. collaudo dal navigatore della nuova MSYS (`M` poi `C`): database e dipendenze si controllano nella posizione esatta `PROGETTI_MDB\MSYS`;
    6. se tutto è a posto si continua con la nuova MSYS, e `MSYS_OLD` si manda nel cestino a mano solo quando si è sicuri. Se qualcosa non va: rinominare `MSYS` in `MSYS_FALLITA` e `MSYS_OLD` di nuovo in `MSYS`, e si continua con la vecchia. `MSYS_FALLITA` si manda nel cestino a mano.

    Prima di ricostruire, il lavoro di casa deve essere su GitHub (`S`, poi push con `SI`): la `Z` porta solo quello che GitHub contiene.
- **Stato di attuazione:** la voce `Z` è costruita nel navigatore unico. Lo scambio delle cartelle e la copia dei `.mdb` sono a mano (passi 3 e 4). Prova completa in ufficio da fare.
- Il navigatore è descritto in dettaglio in [MSYS_06](MSYS_06_OPERAZIONI_COLLETTIVE.md) e nella sezione 00b del master plan.

### Stato del lavoro: ATTIVE, ESEGUITE (DONE), TODO

Regola: questa lista si legge per prima cosa all'inizio di ogni sessione, e si aggiorna a ogni passo completato, ogni volta che un'attività cambia stato. Ogni voce ESEGUITA riporta il commit o lo stato di Git. Le stesse liste sono nei file della cartella MSYS: `TODO.md` (ATTIVE e TODO, il punto da cui riprendere) e `DONE.md` (ESEGUITE). I tre posti devono restare uguali, e a questi si aggiungono le pagine del master plan `MSYS_10_TODO.md` e `MSYS_11_DONE.md` (copie da rigenerare a ogni modifica, poi `genera_master_plan.py` e `menu_msys.py`). Il menu le mette in fondo, dopo i livelli. Se manca il ricordo di dove si era rimasti, si riprende da `TODO.md`.

**ATTIVE (in corso)**
- Prova in ufficio della ricostruzione da zero (CLAUDE.md, sezione 4, passi 1-6): navigatore in `PROGETTI_MDB`, voce `Z`, scambio `MSYS` -> `MSYS_OLD` e `MSYS_NUOVA` -> `MSYS`, copia dei `.mdb`, collaudo. Esito da riportare a casa. Il navigatore unico è su GitHub dall'11/12/2026: in ufficio prima `git pull` della radice, oppure si copia il solo `NAVIGATORE_N01_PRINCIPALE.bat`.

**ESEGUITE (DONE)**
- **Prova della `Z` superata** (11/12/2026, 18:20): con il navigatore unico su GitHub, la `Z` ha ricostruito `MSYS_NUOVA` in 1 minuto e 18 secondi (21 repository clonati, 2 aggiornati, 0 errori, 23 con `.git`; navigatore `2026.12.11-unico-h`, niente N02). Confronto file per file con la MSYS originale: 895 file identici, 130 diversi solo per il fine riga, `.mdb` presenti in entrambe identici; unica differenza di contenuto i file di Sublime non ancora committati. Mancano solo i file esclusi per regola (`AA_SALVATAGGI`, `BACKUP_*`, `06_SALVATAGGI`, `20_LOG`, `LOGS`) e i punti TODO 1-3 (livello 01, `.mdb` di TB40, tre file della radice). `MSYS_NUOVA` mandata nel cestino dopo la prova. Liste aggiornate, poi salvataggi collettivi `S` e push su GitHub con `SI`.
- Recupero del navigatore unico (11/12/2026): il comando 02 PULL delle 17:34 aveva spostato i commit locali non pushati nel ramo `backup_2026_12_11_173443` e riportato `main` a GitHub, cioè alla vecchia `Z` di N02. `main` riportato sul ramo con fast-forward (radice, master plan, `05_HASH`, `08_BAT`); le modifiche non committate rimesse com'erano; le pagine `.html` rigenerate dopo il pull messe in `stash` nel master plan. Nuova prova reale della `Z` a casa: 23 repository, 0 errori, 1 minuto e 13 secondi. Confronto file per file con la MSYS originale: 864 file identici, 128 diversi solo per il fine riga, 34 diversi tutti per lavoro non ancora su GitHub; mancano i file esclusi per regola, più il livello 01, alcuni `.mdb` e tre file della radice (oggi TODO 1-3). Commit `9019e86` (radice) e `24eda3d` (master plan), pushati su GitHub l'11/12/2026 con `05_HASH` (`0f4434f`) e `08_BAT` (`9eaa780`).
- Navigatore: log ben distinto per ogni opzione (cartella `20_LOG\NAVIGATORE\NAV_<lettera>_<NOME>\`, un file per esecuzione con data e ora, intestazione, passi, output, riepilogo, esito; si apre da solo alla fine), righe STATO ed ESITO a schermo con passo e tempo, barra di avanzamento; commit e push con anteprima e `SI` chiesto dal navigatore (`AGGIORNA_TUTTO.ps1`, parametro `-Conferma`); collaudo e profili lanciano direttamente gli script, senza `pause`. `RICOSTRUISCI_LIVELLI.ps1` scrive una riga per repository. Prova con input simulato: `L`, `G` `T`, `G` `U` (anteprima, poi annullato), `Z` (annullata). Prova reale della `Z` a casa: `MSYS_NUOVA` con 23 repository, 0 errori, uguale a GitHub. Commit `9019e86`, pushato l'11/12/2026.
- Menu del master plan: tendina dei menu completi accanto al campo di ricerca (`STRUMENTI\menu_msys.py`, regola in sezione 5); prova in Edge senza finestra: 43 voci, scelta DF14, ricerca dentro il menu scelto, ritorno a tutti i menu. Commit `9019e86`, pushato l'11/12/2026.
- Navigatore unico: N02 accorpato in N01 (PowerShell dentro il `.bat`), voce `Z` che crea `MSYS_NUOVA` vuota e la riempie da GitHub, senza script separati. Eliminati: `08_BAT\NAVIGATORE_N02_DI_SERVIZIO.bat`, `NAVIGATORE_N01_PRINCIPALE.ps1`, `MSYS_SELETTORE.ps1`, `MSYS_RICOSTRUISCI_DA_ZERO.bat`, `STRUMENTI\COPIA_DA_GITHUB.ps1`; voce 04 tolta da `MSYS_COMANDI.txt`. Prova a casa: menu fuori e dentro MSYS con input simulato. Commit locali `b3b5bcd` (radice), `893e5bc` (master plan), `9eaa780` (`08_BAT`), recuperati dal ramo `backup_2026_12_11_173443` e pushati l'11/12/2026.
- Navigatore PowerShell, passo 1 (menu C con selettore a frecce, voce L, avviso Git): commit locale `e8c1d17`.
- Inventario librerie `07_DLL\LIBRERIE.txt`: pubblicato su GitHub, commit `061b0b8`.
- Regole sulle librerie in CLAUDE.md, sezione 4, e master plan del livello `07_DLL`: commit `afc968e` (radice) e `63f63eb` (master plan).
- Navigatori N01 PRINCIPALE e N02 DI SERVIZIO, aiuto `A`, voce `L` a schermata: commit `49a201e` (radice), `ba0761d` (master plan), `e4c27d7` (`08_BAT`), pushati su GitHub.
- Lista ATTIVE / ESEGUITE / TODO e regola sui menu (sezione 5, `MSYS_MENU.js`): commit `49a201e` e `ba0761d`, pushati.
- Backup automatico prima del pull (`STRUMENTI\AGGIORNA_TUTTO.ps1`): commit `ba0761d`, pushato; da provare in ufficio.
- Log nel livello 20 (`20_LOG\`) e registro `NAVIGATORE_LOG.txt`: commit `49a201e` e `e4c27d7`, pushati.
- Copia integrale da GitHub (comando 04, `STRUMENTI\COPIA_DA_GITHUB.ps1`): provata il 10/12/2026 in `MSYS_COPIA_2026_12_10_213135`, 23 repository con `.git`, 0 errori. Commit `ba0761d`, pushato. Lo scambio non è ancora fatto.
- Voce `Z` del navigatore di servizio: copia da GitHub accanto a MSYS, senza il blocco dentro MSYS: commit `72e4fa0` (radice), `a1bd7c4` (master plan), `bc050d2` (`08_BAT`), pushati su GitHub.

**TODO (in ordine)**

1. Livello 01 (`01_FORM_MASTER\MSys_DEF_FORM_MASTER`) senza repository: la `Z` non lo ricostruisce. Mancano 40 file di codice e di progetto (tra cui `OBJECT\CLASSI\*.cls`, bat `git_*` e `Zip_*`, README) e `Msys_DEF_FORM_MASTER.mdb`. Creare il repository su GitHub e aggiungerlo alla mappa.
2. Database `.mdb` trattati in due modi: in 36 microprogetti sono su GitHub (contro la regola 2.1, punto 4); in TB40 sono esclusi solo con `.git/info/exclude`, che non va su GitHub. Decidere una regola sola e applicarla con il `.gitignore` di ogni microprogetto.
3. Radice: il `.gitignore` esclude tutto tranne i file elencati, quindi la `Z` non riporta `A___...A.txt`, `Z___...Z.txt` e `Project_MSYS_PROJECT.sublime-project` (la sezione 7 vuole i progetti Sublime su GitHub). Aggiungerli all'elenco.
4. Comando 02 PULL a casa: con commit non pushati, prima di spostarli nel ramo `backup_` e riportare `main` a GitHub deve avvisare e chiedere SI (sezione 6). La `Z` deve avvisare se la MSYS in uso ha lavoro non ancora su GitHub.
5. Valutare una voce del navigatore che copia i `.mdb` da `MSYS_OLD` nella nuova MSYS (stessi percorsi, senza sovrascrivere), per il passo 4 della ricostruzione.
6. Verifica dei collegamenti con la tabella numerata (primo passo proposto: solo verifica, senza ricostruzione automatica).
7. Scrivere `07_DLL\RIPARA_LIBRERIE.bat`, in modalità di controllo per default.
8. Riparare il riferimento rotto `dao360.dll` e verificare le 8 librerie `DA_VERIFICARE`.
9. Ripetere l'inventario `07_DLL` in ufficio e confrontare i risultati.
10. Riallineare i database che usano `DF14\DLL_LIBRERIE` (Office 2007) a Office 16.
11. Aggiungere al navigatore la voce di controllo librerie (ancora mancante).
12. Decidere se tenere `MSYS_GESTIONE_ATTIVITA - Copia.bat` nella cartella MSYS (copia di prova, da cancellare a mano se non serve).
13. Verificare che ogni menu master e sottomenu di progetto sia nella mappa dei microprogetti (sezione 04 del master plan) e quindi nel menu `MSYS_MENU.js`; provare il campo di ricerca del menu.
14. Schema dei nomi v2 (CLAUDE.md, sezione 2.6): decidere i punti aperti della 2.6.8, poi approvare e seguire il piano della 2.6.9.

### Navigatori: regole (da rispettare a ogni modifica o nuovo progetto)

- C'è **un solo navigatore**: `NAVIGATORE_N01_PRINCIPALE.bat` (radice MSYS). Il PowerShell sta dentro lo stesso file `.bat`: non servono altri `.ps1` per il navigatore. Il vecchio servizio `08_BAT\NAVIGATORE_N02_DI_SERVIZIO.bat` è eliminato: le sue voci sono nel principale.
- Dentro MSYS il menu è completo: `C` comandi da `MSYS_COMANDI.txt` (selettore con le frecce), `L` elenco comandi, `M` master plan, `G` git collettivo, `S` salvataggi, `R` profili Windows Terminal, `Z` ricostruzione da zero, `A` aiuto, `0` esci.
- Fuori da MSYS (per esempio in `PROGETTI_MDB`) il navigatore offre solo `Z` e `A`: serve a ricostruire una MSYS da zero senza nessuna cartella già pronta.
- `Z` crea `MSYS_NUOVA` fuori dalla MSYS in uso e la riempie da GitHub: dentro MSYS nella cartella sopra (`PROGETTI_MDB`), fuori accanto al navigatore. Funziona anche dentro MSYS, senza blocchi. Se `MSYS_NUOVA` non esiste la crea, se è vuota la usa, se è piena si ferma e non tocca nulla.
- **Ogni voce torna al menu principale**: al termine di un'azione, con Invio o con `0`. Nessuna schermata lascia l'utente bloccato.
- I comandi che modificano file (CONFERMA = `S` in `MSYS_COMANDI.txt`, oppure le voci del menu che chiedono SI) chiedono di digitare SI prima di eseguire. Un comando nuovo va aggiunto al file con ID, menu, comando, significato e conferma.
- L'intestazione del navigatore segnala con un avviso il file che non corrisponde a GitHub. Prima di una release si committa o si ripristina.
- Ogni voce nuova o cambiata si descrive nel master plan generale (pagina `MSYS_06_OPERAZIONI_COLLETTIVE`) nello stesso commit, con la regola R9.

### NAVIGATORE PRINCIPALE: opzioni e uso

Riferimento unico per l'uso del navigatore: in caso di dubbio si apre questa pagina nel master plan (menu **REGOLE DI PROGRAMMAZIONE**, oppure ricerca `navigatore`). Se il navigatore cambia, questa voce si aggiorna nello stesso commit.

**Avvio.** Doppio clic su `NAVIGATORE_N01_PRINCIPALE.bat`, nella radice MSYS. In alto compaiono la versione, la cartella, dove vanno i log e, in giallo, un avviso se il file non corrisponde a GitHub. Ogni opzione torna al menu con Invio o con `0`.

**Log e riga di stato.** Ogni funzione mostra:
- `LOG DI QUESTA FUNZIONE:` il file del suo log: ogni opzione ha la sua cartella in `20_LOG\NAVIGATORE\` (per esempio `NAV_G_P_GIT_PULL\`, `NAV_Z_RICOSTRUZIONE\`) e ogni esecuzione un file nuovo con data e ora;
- righe gialle `STATO  ora  [codice]  passo N: cosa sta facendo  (trascorsi mm:ss)`, e alla fine di ogni passo `terminato: OK` oppure `ERRORE` con il numero di righe; le righe di errore sono rosse;
- in alto nella finestra la barra di avanzamento con il passo, le righe ricevute e l'ultima riga: se cambia, il codice sta procedendo;
- una riga `RIEPILOGO` (passi riusciti e con errori) e una riga finale `ESITO`: verde OK, gialla ANNULLATA (nulla toccato), rossa ERRORE;
- alla fine il log si apre da solo con il Blocco note; con `L` si riapre, con Invio si torna al menu.

Il log della funzione contiene gli stessi passi e tutto l'output dei programmi richiamati. Il registro `20_LOG\NAVIGATORE_LOG.txt` riassume tutte le funzioni: una riga INIZIO e una FINE con l'esito. La `Z` scrive il log anche dentro `MSYS_NUOVA\20_LOG\RICOSTRUZIONE_LOG.txt`, dopo il clone della radice.

**Dove sta il navigatore e cosa mostra**

| Posizione | Opzioni disponibili | Uso |
|---|---|---|
| dentro MSYS (radice) | tutte: `C` `L` `M` `G` `S` `R` `Z` `A` `0` | uso di ogni giorno |
| fuori da MSYS (per esempio `PROGETTI_MDB`) | solo `Z` `A` `0` | recovery, quando la MSYS in uso non funziona più o manca |

**Le opzioni**

| Opzione | Sotto-opzioni | Cosa fa | Chiede | Scrive in |
|---|---|---|---|---|
| **C** comandi da file | frecce su/giù, Invio esegue, Esc annulla | esegue un comando di `MSYS_COMANDI.txt`: `01` stato, `02` pull, `03` push | `SI` per i comandi con conferma `S` (push) | dipende dal comando |
| **L** elenco comandi | Invio torna | mostra i comandi di `MSYS_COMANDI.txt` e il comando che esegue ciascuno | niente | niente |
| **M** master plan | `A` apri | apre il master plan generale | niente | niente |
| | `R` rigenera | rigenera pagine e menu del master plan generale (`genera_master_plan.py`, `menu_msys.py`), poi lo apre | niente | `MASTER_PLAN\` |
| | `M` microprogetti | rigenera la sezione generata del master plan di ogni microprogetto | niente | master plan dei microprogetti |
| | `C` collaudo | compila tutti i database su copie, controlla collegamenti, `PtrSafe`, riferimenti | **Access chiuso** | `MSYS_03_COLLAUDO`, `20_LOG\` |
| **G** git collettivo | `T` stato | stato di ogni repository rispetto a GitHub | niente | niente |
| | `P` pull | `git pull --ff-only` di ogni repository, con backup prima; mai forzato | niente | copie locali |
| | `C` commit | anteprima dei repository con modifiche, poi commit locale | il messaggio, poi `SI` dopo l'anteprima | repository locali |
| | `U` push | anteprima dei repository con commit pendenti, poi invio su GitHub | `SI` dopo l'anteprima | GitHub |
| | `F` manifesti | manifest hash del codice puro | `CASA` o `UFFICIO` | `05_HASH\` |
| **S** salvataggi | `T` tutti, `U` un progetto (es. `DF14`) | archivio 7z per progetto, metadati `.git`, manifest CASA; non cancella mai | **Access chiuso**, `SI` | `06_SALVATAGGI\`, `20_LOG\` |
| **R** profili Windows Terminal | `A` aggiorna, `O` apri | aggiorna i profili ACCESS (backup di `settings.json` prima) o apre il profilo ACCESS MSYS | niente | `settings.json` di Windows Terminal |
| **Z** ricostruzione da zero | | crea `MSYS_NUOVA` fuori dalla MSYS in uso e la riempie da GitHub (radice con il navigatore, master plan, tutti i repository della mappa, livelli). Dentro MSYS la crea nella cartella sopra (`PROGETTI_MDB\MSYS_NUOVA`), fuori accanto al navigatore. Non scrive mai nella MSYS in uso, tranne il suo log in `20_LOG`. Se `MSYS_NUOVA` è piena si ferma | `SI` | `MSYS_NUOVA\`, log in `20_LOG\NAVIGATORE\NAV_Z_RICOSTRUZIONE\` e `MSYS_NUOVA\20_LOG\RICOSTRUZIONE_LOG.txt` |
| **A** aiuto | `G` apre questa guida nel browser, Invio torna | sintesi delle opzioni e delle sequenze casa/ufficio, con il rimando a questa guida per l'esame approfondito | niente | niente |
| **0** esci | | chiude il navigatore | niente | registro |

**Quando usarle**

- **A casa, inizio lavoro:** `G` `T` (stato), poi `G` `P` (pull).
- **A casa, fine lavoro:** `M` `M` se sono cambiati oggetti di un microprogetto; `M` `C` collaudo; `G` `F` con `CASA`; `S` `T` salvataggi; `G` `U` push con `SI`.
- **In ufficio:** solo `G` `T`, `G` `P` e `G` `F` con `UFFICIO`. Niente push e niente salvataggi di sviluppo (R7).
- **Recovery, quando non funziona più nulla:** `Z`, poi i passi a mano della ricostruzione (sezione 4, "Ricostruzione da zero da GitHub").
- **Dubbi sul menu:** `A` per la sintesi a schermo; da lì `G` apre questa pagina per l'esame approfondito.
- **Qualcosa non è andato:** si apre il log indicato nella riga `Log:` sotto l'ESITO, oppure si cerca l'ultima riga FINE in `20_LOG\NAVIGATORE_LOG.txt`.

### Librerie di sistema (07_DLL)

- La fonte unica delle librerie di sistema usate dai progetti Access è `07_DLL\LIBRERIE.txt`: una riga per libreria, con nome, GUID, versione, percorso, SHA-256 e stato. Nessun altro file elenca librerie.
- Le librerie non si copiano dentro i microprogetti né in MSYS: restano dove le ha installate Office, e i riferimenti puntano lì. Non si copiano file di sistema in System32 o nelle cartelle di Office.
- Una riga con stato `DA_VERIFICARE` o `REGISTRATO_MA_FILE_NON_TROVATO` blocca la ricostruzione dei riferimenti del database che la usa, finché non è risolta.
- Un riferimento VBA rotto si ripara con la routine `RIFERIMENTO_RIAGGANCIA` (modulo del database), passando GUID e versione della riga corrispondente.
- La registrazione di Windows (`regsvr32`, `regtlib`) passa dallo script `07_DLL\RIPARA_LIBRERIE.bat`, che in modalità di controllo non modifica nulla e richiede SI prima di registrare.
- Un database che punta a una copia esterna (per esempio `DF14\DLL_LIBRERIE`, versione di Office 2007) va riallineato alla versione installata.
- Il master plan del livello è `07_DLL\MASTER_PLAN_07_DLL.md`.

## 5. Master plan e file generati

- **Menu master e sottomenu di tutti i progetti**: un solo elenco navigabile, il menu ad albero `MASTER_PLAN\MSYS_MENU.js`, generato da `STRUMENTI\menu_msys.py`. Deve restare filtrabile e navigabile (rami aperti e chiusi). In alto ha due strumenti che lavorano insieme: il **campo di ricerca** per parti di parola e il **menu a tendina** dei menu completi (ogni ramo principale e ogni microprogetto dei livelli). La tendina mostra un solo menu, la ricerca filtra dentro quel menu, e "Tutti i menu" ripristina tutto. La scelta resta salvata nel browser. Non si copia il menu dentro le singole pagine.
- Ogni menu di progetto compare nella mappa dei microprogetti (sezione 04 del master plan, con codice e compito): un menu che non è nella mappa non entra nell'albero.
- Dopo ogni modifica di menu o pagina si rigenerano nell'ordine `genera_master_plan.py`, poi `menu_msys.py`.

- Dopo ogni modifica al master plan si rigenerano le pagine con `STRUMENTI\genera_master_plan.py`. `.md` e `.html` restano allineati.
- L'indice finale di questa pagina (sezione 11: sommario gerarchico e indice alfabetico) si rigenera con `STRUMENTI\GENERA_INDICE_REGOLE.ps1` dopo ogni modifica di `CLAUDE.md`, poi con `genera_master_plan.py`. Il master plan generale lo ripete come ultima pagina (`MSYS_00_INDICE_ALFABETICO`), copiandolo da questa sezione: la fonte resta questa.
- Non si modificano a mano i file generati: `MSYS_0*.html`, `MSYS_01_INVENTARIO.md`, `MSYS_03_COLLAUDO.md`, `MSYS_09_GITHUB.md`, `MSYS_MENU.js`.
- Il master plan **non contiene regole**: se una regola cambia, si cambia qui, e il master plan la mostra come pagina.

## 6. Git

- **Commit automatici**: `S` committa ogni repository che ha modifiche, un commit per repository, con messaggio standard e la riga Co-Authored-By. Non si committa a mano codice o regole senza richiesta.
- **Push manuale**: il push su GitHub si fa solo con `SI` (R9). Mai `--force`.
- Prima di ogni modifica si controlla lo stato (`git status`) e si dice all'utente cosa cambia.
- **Prima del PULL, il push.** A casa il comando 02 PULL non si lancia con commit non ancora su GitHub: il backup automatico li sposta nel ramo `backup_<data-ora>` e riporta `main` alla versione di GitHub (`reset --hard @{u}`). L'11/12/2026 è successo al navigatore unico: il lavoro non era perso, ma `main` era tornato alla versione vecchia. Prima si committa e si fa il push con `SI`, poi il pull.
- **Recupero da un ramo `backup_`**: `main` si riporta sul ramo con `git merge --ff-only backup_<data-ora>` in ogni repository che lo ha; il commit finale "BACKUP automatico" si riporta a modifiche non committate (`git reset --soft HEAD~1`, poi `git reset`). Il PULL tiene solo gli ultimi 5 rami `backup_`: il recupero va fatto subito.

## 7. Allineamento dopo ogni modifica

Ogni modifica ed ogni aggiornamento deve allineare, nell'ordine:
15. **GitHub**: allineati i livelli che hanno un repository: 00 (`MSys_DEF_MSYS_PROJECT`), 02 (`02_MODELLO_DF`), 03 (`03_ARCHIVI_TB`), 04 (`04_TREEVIEW`), 05 (`05_HASH`), 08 (`08_BAT`), e i file liberi della radice MSYS (repository `MSYS_RADICE`). I commit li fa `S` in automatico; la pubblicazione su GitHub (push) solo con `SI`.
   - **Tutti i microprogetti** sono salvati su GitHub, **compresi i file liberi** nella cartella del microprogetto (readme, `.md`, `.bat`, `.ps1`, progetti Sublime), escluse le sottocartelle di salvataggio `AA_SALVATAGGI`, `AA_BACKUP_GITHUB` e `BACKUP_*`, che restano solo in locale.
   - **Il livello 06 (`06_SALVATAGGI`) non va mai su GitHub**: resta solo in locale, come archivio di recupero.
   - **Cartelle locali di ogni microprogetto**: `AA_SALVATAGGI`, `AA_BACKUP_GITHUB` e `BACKUP_*` vanno nel `.gitignore` di **tutti** i microprogetti (DFxx, TBxx, UTxx, DEF e progetti cliente), e restano solo in locale. Un microprogetto nuovo parte con queste righe nel `.gitignore`.
   - **File dei repository**: su GitHub vanno i file di progetto e il `.gitignore` e il `.gitattributes`, che sono file tracciati. La cartella `.git` non si carica come file: è il repository stesso, e il suo contenuto arriva su GitHub con i commit.
   - **`git status`**: prima di ogni allineamento e di ogni salvataggio si controlla `git status` di ogni repository. Pulito oppure con modifiche: l'esito va scritto nel log del salvataggio, e le modifiche non committate si dichiarano all'utente.
   - Il livello 01 (`01_FORM_MASTER`) non ha ancora un repository: finché non viene creato, non c'è nulla da pubblicare per quel livello.
16. **Salvataggi**: `S` (salvataggi collettivi) con Access chiuso, dopo che il codice è committato.
17. **Master plan**: si rigenerano il master plan generale e i micro master plan con `STRUMENTI\genera_master_plan.py` (e `richiami_msys.py` / `menu_msys.py` se cambiano i richiami o il menu).
18. **Hash (`05_HASH`)**: si rigenerano i manifest del codice puro con `05_HASH\GENERA_MANIFEST_HASH.ps1` (`HASH_GIACOMO_CASA` e `HASH_GIACOMO_UFFICIO`) e si rifà il confronto con `05_HASH\CONFRONTA_HASH.ps1` (`CONFRONTO_CASA.html`). Il manifest deve riflettere il codice committato, non quello prima della modifica. `S` lo fa in automatico per CASA, dopo i commit: rigenera il manifest, committa `05_HASH` e copia i manifest in `06_SALVATAGGI\HASH_SALVATAGGI` (con progressivo). Il manifest UFFICIO si genera solo in ufficio.

Dopo i quattro passi `git status` deve essere pulito, oppure l'utente deve sapere perché non lo è.

## 8. Regole generali R1–R9

Queste regole valgono per tutti i microprogetti. Prima di ogni modifica a un microprogetto si controlla questa sezione (lista di controllo in fondo).

### R1 Responsabilita' e proprietario

- Ogni microprogetto ha **una sola responsabilita'** (TB12 = classi di base, TB30 = trasferimento oggetti, TB99 = collegamenti, ...).
- Ogni oggetto ha **un solo proprietario**: si crea e si corregge solo nel microprogetto che lo possiede.
  Le copie negli altri microprogetti **non si modificano mai a mano**: si corregge nel proprietario e si ritrasferisce.
- Si crea un nuovo microprogetto quando un pezzo serve a piu' clienti o ha una vita propria; ogni divisione in piu'
  aggiunge collegamenti e versioni da tenere allineati.

### R2 Dipendenze in una sola direzione

- Un microprogetto usa quelli "sotto" di lui (base comune TB12, definizioni DF) e mai il contrario.
- Nessun giro circolare (A usa B e B usa A).
- Un cliente **non apre** il database di un altro microprogetto per usarne il codice: ne riceve una copia (R3).
  Il riferimento VBA a un altro .mdb come libreria e' escluso: se quel file manca o si sposta, il cliente non compila piu'
  e il percorso cambia tra casa e ufficio.

### R3 Dati collegati, codice trasferito

- I **dati** si collegano (tabelle collegate, catalogo in TB99).
- Il **codice** (classi, moduli, form) si trasferisce con **TB30** dal proprietario ai clienti, sempre dopo una copia
  di sicurezza della destinazione.
- Verso i **macroprogetti clienti** (lavori pubblici, condominio, ...) si trasferiscono **solo le classi** `MSys_TB12_Cls*`
  (vedi R4 e "MSYS lavora da solo"). Form, query, moduli e tabelle di MSYS non escono da MSYS.
- Tra i **microprogetti di MSYS** si possono trasferire anche form e moduli (es. la form GESTIONI di TB12), sempre dal
  proprietario.

### R4 Classi della base comune (TB12)

19. `MSys_TB12_Cls01_LOG` non dipende da niente; le altre classi dipendono **solo** da `Cls01_LOG`.
20. Tutti i log passano da `Cls01_LOG` e finiscono in `<cartella del database in cui gira la classe>\Logs\`.
21. Le classi non bloccano il programma: restituiscono `True`/`False` e il motivo in `UltimoErrore`; i messaggi a video
   solo tramite la proprieta' `MostraAvvisi`.
22. I metodi di controllo ricevono il **punto di chiamata** (es. `"TB01_FrmElencoAtti.cmdAggiorna_Click #03.02#"`), che va nel log.
23. Solo percorsi relativi al database in cui girano (`CurrentProject.Path`), mai percorsi di altri progetti scritti nel codice.
24. Ogni classe ha la costante `VERSIONE`; TB30 la usa per trovare i clienti con classi vecchie.
25. Le classi lavorano sul database in cui girano: in TB12 sui file di TB12, nel cliente sui file del cliente.

### R5 Controllo prima dell'uso

Prima di usare un oggetto che potrebbe mancare (form di un altro microprogetto, query collegata, form MASTER non aperta)
il codice lo controlla con `MSys_TB12_cls05_GestioneOggettiAccess`: se manca o non e' pronto compare un avviso,
l'operazione si annulla e il log registra il punto di chiamata. Niente errori VBA davanti all'utente.

### R6 Documentazione di ogni microprogetto

**Principio: vista dall'alto e dettaglio, navigazione integrata, una spiegazione in un solo posto**

| | Master plan generale (livello 0) | Micro master plan (livello 1 e 2) |
|---|---|---|
| Contiene | la **vista dall'alto**: regole per tutti (questa pagina), livelli, mappa, workflow, collegamenti, decisioni, aggiornamenti | il **dettaglio** del microprogetto: oggetti, tabelle, form, classi, test, stato, decisioni proprie |
| Struttura visibile | la **macro struttura**: tutte le cartelle di MSYS ([MSYS_05](MSYS_05_STRUTTURA_E_COLLEGAMENTI.md)) | la **micro struttura**: le cartelle e i database del microprogetto |
| Non contiene | il dettaglio interno di un microprogetto (una riga + link) | la spiegazione delle regole generali (solo il richiamo con il link) |
| Navigazione | dall'alto in basso | dal basso in alto, e verso gli altri microprogetti |

- **Menu ad albero unico** a sinistra in **tutte** le pagine (pulsante "☰ MSYS"): livello 0 (master plan generale, regole,
  macro struttura, collaudo...), livello 1 (applicazione MASTER), livello 2 (ogni microprogetto con le sue sezioni e
  la sua **Struttura della cartella**). E' un solo file, `MASTER_PLAN\MSYS_MENU.js`, generato da `STRUMENTI\menu_msys.py`
  leggendo la mappa #04 e i titoli delle pagine: non si scrive a mano e non si ripete nelle pagine.
- **Ogni spiegazione sta in un solo posto**; altrove c'e' solo un link con una riga che dice di cosa si tratta. Se serve
  a piu' microprogetti sale nel generale; se serve a uno solo scende nel suo master plan.
- **Ogni master plan rende visibile la sua struttura**: il generale la macro struttura, ogni microprogetto la propria
  micro struttura (nel menu). La regola vale per tutti i microprogetti, anche per quelli nuovi.
- Ogni microprogetto ha `MASTER_PLAN\<COD>_00_MASTER_PLAN.md` (sorgente) e il suo `.html`, generato dal `.md`.
- Gli screenshot stanno in `MASTER_PLAN\IMMAGINI\`.
- Il master plan del microprogetto si apre dalla sua form principale con il pulsante **MASTER PLAN**
  (in TB12: `Msys_TB12_FILES_FrmM01_GESTIONI`), che mostra una descrizione al passaggio del mouse.
- Il master plan del microprogetto comincia con il **blocco dei richiami** alle regole generali: link a questo master
  plan, alla struttura delle cartelle, agli aggiornamenti e i **promemoria** delle regole da tenere a mente (es. R8), ognuno
  con una riga che dice cosa fa e il link alla spiegazione completa qui. Il blocco e' uguale per tutti e lo scrive
  `STRUMENTI\richiami_msys.py` (anche nelle schede dei microprogetti senza master plan): **la spiegazione sta solo qui**.

### R7 Nomi, 64 bit, salvataggi

Valgono le sezioni 1 e 2 (nomi e 64 bit) e la sezione 4 (salvataggi). Un microprogetto si lavora in **un solo file** portato tra casa e ufficio
con GitHub: niente copie parallele (es. `_UFFICIO`) da riallineare a mano.

**Casa = sviluppo, ufficio = uso**. Il PC dell'ufficio ha 4 GB di memoria (2 GB occupati da Windows 11):
Access li' e' troppo lento per sviluppare.

| | Casa | Ufficio |
| --- | --- | --- |
| Modifiche a oggetti, codice, master plan | **si', solo qui** | no |
| GitHub | commit e push | solo pull (GitHub prevale sulla copia locale) |
| Uso dei progetti (lavori pubblici, condominio, ...) | si' | si' |

Conseguenze:
- In ufficio non si fa commit: aprire un .mdb lo modifica comunque (Access riscrive il file), quindi il pull deve poter
  sovrascrivere la copia locale.
- MSYS deve essere **leggero**: database compattati, niente lavori pesanti all'avvio, front-end piccoli. Il collaudo (#13) e
  le dimensioni dell'inventario servono anche a questo.

### R8 Servizi tra microprogetti

**In breve**: un microprogetto che vuole usare la form o la funzione di un altro **non la copia**: **apre l'altro
microprogetto come programma separato** e gli passa un parametro (di solito il percorso del proprio database).
Il servizio resta in un solo posto, nel suo proprietario (R1), e tutti lo usano.

**Esempio**: mi trovo in **DF13** e voglio vedere tabelle, query, form, moduli e collegamenti di DF13 con la form di navigazione di
**TB99** (`Msys_TB99_LINK_FrmM02_GE_LINK`), senza importare in DF13 nessun oggetto di TB99.

```
  CLIENTE  (es. DF13)                                PROPRIETARIO DEL SERVIZIO  (es. TB99)
  pulsante "NAVIGA"                                  MSys_TB99_LINK.mdb
     |  apre un secondo Access con                       |  all'avvio legge il parametro: Command()
     |  msaccess.exe <TB99.mdb> /cmd <DF13.mdb>  ------> |  apre DF13 in SOLA LETTURA (DAO)
     |                                                   |  mostra la form di navigazione su DF13
  DF13 resta com'e': nessun oggetto copiato             chiudendo TB99 si torna a DF13
```

**Codice nel cliente** (poche righe, oppure il metodo `ApriServizio` di una classe TB12 quando ci sara'):

```vba
Private Sub cmdNaviga_Click()
    Dim tb99 As String
    tb99 = CurrentProject.Path & "\..\..\MSys_TB99_LINK\MDB\MSys_TB99_LINK.mdb"   ' percorso RELATIVO (casa e ufficio)
    If Len(Dir$(tb99)) = 0 Then MsgBox "Servizio TB99 non trovato: " & tb99, vbExclamation: Exit Sub   ' R5
    Shell """" & SysCmd(acSysCmdAccessDir) & "MSACCESS.EXE"" """ & tb99 & """ /cmd """ & CurrentProject.FullName & """", vbNormalFocus
End Sub
```

**Nel proprietario**: all'avvio legge `Command()`; se contiene il percorso di un database, apre la form del servizio
su quel database, **solo in lettura**; se e' vuoto si comporta come sempre.

**Regole**

26. **Niente copie**: form, query e moduli del servizio restano solo nel proprietario. Migliorando il servizio, tutti i
   clienti hanno subito la versione nuova.
27. **Niente riferimenti VBA** a un altro database (R2): se il proprietario manca, il cliente compila e funziona lo stesso;
   il pulsante lo segnala con un messaggio (R5).
28. **Percorso relativo** dalla cartella del cliente (`..\..\<microprogetto>\MDB\...`): uguale a casa e in ufficio.
29. **Sola lettura**: il servizio legge il database del cliente ma non lo modifica. Per modificare si va nel proprietario.
30. **Un parametro solo**, semplice: il percorso del database del cliente (eventualmente `percorso|opzione`).
31. **Memoria**: sono due Access aperti insieme (in ufficio circa 150-250 MB in piu'): chiudere il servizio quando si e' finito.
32. Ogni servizio offerto e' nel **catalogo dei servizi** (sezione 01d del master plan generale) e descritto nel master plan del proprietario.

**Perche' non le alternative**: il riferimento VBA a un altro .mdb come libreria blocca la compilazione del cliente se il
file manca o si sposta (R2); una classe copiata nel cliente non puo' portarsi dietro una form, quindi si finirebbe per
copiare anche la form (R1).

### R9 Operazioni collettive

Le operazioni che lavorano su piu' microprogetti insieme (pull, push, manifest, master plan, salvataggi) stanno in **un solo menu**,
`NAVIGATORE_N01_PRINCIPALE.bat`, e sono descritte in [MSYS_06](MSYS_06_OPERAZIONI_COLLETTIVE.md): cosa fa ogni voce, dove scrive, cosa richiede.

- Un nuovo bat collettivo si aggiunge a MSYS_06 e al menu **nello stesso momento**; senza descrizione non si usa.
- Nessuna operazione collettiva forza git, sovrascrive o cancella archivi: pull solo `--ff-only`, push solo con `SI`, salvataggi solo aggiuntivi.
- All'ufficio solo lettura e pull (R7): niente push e niente salvataggi di sviluppo.

**Why:** a fine 2026 le operazioni collettive erano sparse tra radice MSYS e `STRUMENTI\` e non si sapeva cosa facessero senza leggere lo script.

### Lista di controllo prima di modificare un microprogetto

33. La modifica rispetta R1-R9? Se no: prima si decide qui l'eccezione o la nuova regola.
34. Chi usa gli oggetti che cambio? (inventario, catalogo TB99, clienti di TB12)
35. Copia di sicurezza del database (`MDB\BACKUP_CLAUDE_*`).
36. Modifica, poi compilazione e test.
37. Aggiorno il master plan del microprogetto e, se cambia una regola o lo stato, questo file e il master plan generale (#10, #11, #12).

## 9. Esempi di costruzione (microprogetto MSys_DF14)

`MSys_DF14` applica già parte di queste regole:
- tabella `Msys_DF14_Tbl01_DLL`;
- form `Msys_DF14_Frm01_S01_ELENCO_DLL` e `Msys_DF14_Frm01_M01_GESTIONE_DLL`.

Da adeguare allo schema della sezione 2 quando si rinomina il progetto: `MSY_DF14_T01FRM_S01_ELENCO` e così via.

Tre esempi collegati in catena: **query di servizio -> form con sottoform -> report**. Regole valide per tutti gli esempi:
- ogni oggetto ha la **Description** (nome esteso e attività), senza la quale non è accettato;
- il nome completo sta sotto i 64 caratteri;
- non si copia una form o una query in un altro microprogetto: si usa il servizio o si collegano i dati (R1, R3, R8);
- dopo la modifica: compilazione, poi `NAVIGATORE_N01_PRINCIPALE.bat` (M, poi M: rigenera microprogetti) per aggiornare la tabella degli oggetti.

### 9.1 Esempio 1 - Query di selezione di servizio

Serve alle form e ai report per avere l'elenco delle librerie, senza ripetere il SQL in ogni oggetto.

| Passo | Cosa fare |
|---|---|
| 1 | Crea una query nel database del microprogetto con origine la tabella `Msys_DF14_Tbl01_DLL`. Oggi DF14 ha un solo file (`MSys_DF14.mdb`); quando si separa il front-end, la query va nel `GE_MSys_DF14.mdb` |
| 2 | Nome: `MSY_DF14_T01SEL_G01_DLL_ELENCO` (tipo `SEL`, ruolo `G`, progressivo `01`) |
| 3 | SQL, solo lettura: `SELECT * FROM Msys_DF14_Tbl01_DLL ORDER BY <campo nome>;` (il nome del campo si prende dalla struttura della tabella: va verificato nel database) |
| 4 | Description: `Elenco delle librerie DLL registrate, in ordine di nome. Origine dati delle form e dei report di DF14.` |
| 5 | Controllo: aprila, deve mostrare le righe della tabella, senza errori |

Una query di sola selezione non modifica i dati: per aggiornare, inserire o cancellare servono query separate con il tipo `UPD`, `INS` o `DEL`.

### 9.2 Esempio 2 - Form master con sottoform

Mostra le librerie in una form master (la gestione) e un elenco nella sottoform.

| Passo | Cosa fare |
|---|---|
| 1 | Sottoform: origine = query `MSY_DF14_T01SEL_G01_DLL_ELENCO`; nome `MSY_DF14_T01FRM_S01_ELENCO_DLL` (ruolo `S`); Description: `Elenco delle librerie DLL, figlio della gestione.` |
| 2 | Master: origine = tabella `Msys_DF14_Tbl01_DLL`; nome `MSY_DF14_T01FRM_M01_GESTIONE_DLL` (ruolo `M`); Description: `Gestione delle librerie DLL di DF14: scelta, modifica, nuova libreria.` |
| 3 | Collega master e sottoform sul campo chiave (proprietà Collega campi master / Collega campi figlio) |
| 4 | Nella sottoform si lavora solo sulla vista: le modifiche ai dati passano dalla tabella o dalle query `UPD`/`INS` |
| 5 | Controllo: sfoglia le librerie dal master, la sottoform deve seguire la riga selezionata |

Oggi in DF14 esistono `Msys_DF14_Frm01_M01_GESTIONE_DLL` e `Msys_DF14_Frm01_S01_ELENCO_DLL`: sono le stesse due form, con il nome vecchio.

### 9.3 Esempio 3 - Report con sotto-report

Stampa l'elenco delle librerie con il dettaglio delle righe.

| Passo | Cosa fare |
|---|---|
| 1 | Report master: origine = query `MSY_DF14_T01SEL_G01_DLL_ELENCO` (si riusa il servizio, non si copia il SQL); nome `MSY_DF14_T01RPT_M01_STAMPA_DLL` (ruolo `M`); Description: `Stampa dell'elenco delle librerie DLL di DF14.` |
| 2 | Sotto-report: origine = una query di selezione dedicata, da creare, per esempio `MSY_DF14_T01SEL_G02_DLL_RIGHE`; nome `MSY_DF14_T01RPT_S01_RIGHE_DLL` (ruolo `S`); Description: `Righe di dettaglio di ogni libreria, figlio della stampa.` |
| 3 | Collega i due report sul campo chiave, come per le form |
| 4 | Controllo: anteprima di stampa con due o tre librerie, verificando che il dettaglio sia sotto ciascuna |

Se la stampa serve anche ad altri microprogetti, non si copia il report: si decide nel proprietario (R1) e si usa il servizio (R8).

## 10. Salvataggi di `.git` e `.gitignore`

Oltre a GitHub, i metadati dei repository (la cartella `.git`, il `.gitignore`, il `.gitattributes`) si salvano **anche in locale**, così che un repository si possa ricostruire senza dipendere da GitHub.

- **Cartella madre MSYS**: il navigatore (`S` salvataggi) salva su `C:` nella cartella `06_SALVATAGGI` una copia di `.git` e `.gitignore` di **ogni** repository di MSYS (radice, `00`, `02`, `03`, `04`, `05`, `08`), con data e progressivo, senza sovrascrivere.
- **Ogni microprogetto**: i salvataggi locali stanno in `AA_SALVATAGGI` dentro la cartella del microprogetto. Lì il salvataggio copia `.git` e `.gitignore` del microprogetto. `AA_SALVATAGGI` non va mai su GitHub.
- Il `.git` non si cancella e non si sovrascrive: ogni salvataggio è una copia nuova con data.
- Il salvataggio dei metadati non sostituisce quello di GitHub: si fanno entrambi (il punto 1 della sezione 7 resta valido).
- In locale si salvano: la cartella `.git` e il `.gitignore` di ogni repository, più l'esito di `git status` di ogni repository nel log del salvataggio.
- **Manifest hash**: ogni salvataggio copia i manifest CASA (`HASH_GIACOMO_CASA.txt` e `.html`) in `06_SALVATAGGI\HASH_SALVATAGGI`, con data e progressivo, senza sovrascrivere. Il manifest UFFICIO non passa da qui: si genera in ufficio. Su GitHub vanno solo i file del repository, incluso il `.gitignore`: la cartella `.git` non si carica come file.

**Stato di attuazione**: queste regole sono scritte qui; il navigatore e gli script di salvataggio non le fanno ancora tutte. Finché non lo fanno, va dichiarato all'utente.

## 11. Indice delle regole (generato)

Generato da `00_PROGETTO_MASTER_PLAN\MSys_DEF_MSYS_PROJECT\STRUMENTI\GENERA_INDICE_REGOLE.ps1`: non modificare a mano. Dopo ogni modifica di questo file si rigenera con lo script, poi con `genera_master_plan.py`.

**Sommario gerarchico**

- **[0. Indice e parole chiave](#0-indice-e-parole-chiave)**
- **[1. Solo a 64 bit](#1-solo-a-64-bit)**
- **[2. Nomi, codici e struttura](#2-nomi-codici-e-struttura)**
    - [2.1 Regole d'oro](#2-1-regole-d-oro)
    - [2.2 Progetto e microprogetto](#2-2-progetto-e-microprogetto)
    - [2.3 Schema del nome](#2-3-schema-del-nome)
    - [2.4 Tabelle](#2-4-tabelle)
    - [2.5 Flusso di lavoro](#2-5-flusso-di-lavoro)
    - [2.6 Schema dei nomi v2 (proposta, da approvare)](#2-6-schema-dei-nomi-v2-proposta-da-approvare)
- **[3. Codice in testo e hash](#3-codice-in-testo-e-hash)**
- **[4. Navigatore e salvataggi](#4-navigatore-e-salvataggi)**
    - [Stato del lavoro: ATTIVE, ESEGUITE (DONE), TODO](#stato-del-lavoro-attive-eseguite-done-todo)
    - [Navigatori: regole (da rispettare a ogni modifica o nuovo progetto)](#navigatori-regole-da-rispettare-a-ogni-modifica-o-nuovo-progetto)
    - [NAVIGATORE PRINCIPALE: opzioni e uso](#navigatore-principale-opzioni-e-uso)
    - [Librerie di sistema (07_DLL)](#librerie-di-sistema-07-dll)
- **[5. Master plan e file generati](#5-master-plan-e-file-generati)**
- **[6. Git](#6-git)**
- **[7. Allineamento dopo ogni modifica](#7-allineamento-dopo-ogni-modifica)**
- **[8. Regole generali R1–R9](#8-regole-generali-r1-r9)**
    - [R1 Responsabilita' e proprietario](#r1-responsabilita-e-proprietario)
    - [R2 Dipendenze in una sola direzione](#r2-dipendenze-in-una-sola-direzione)
    - [R3 Dati collegati, codice trasferito](#r3-dati-collegati-codice-trasferito)
    - [R4 Classi della base comune (TB12)](#r4-classi-della-base-comune-tb12)
    - [R5 Controllo prima dell'uso](#r5-controllo-prima-dell-uso)
    - [R6 Documentazione di ogni microprogetto](#r6-documentazione-di-ogni-microprogetto)
    - [R7 Nomi, 64 bit, salvataggi](#r7-nomi-64-bit-salvataggi)
    - [R8 Servizi tra microprogetti](#r8-servizi-tra-microprogetti)
    - [R9 Operazioni collettive](#r9-operazioni-collettive)
    - [Lista di controllo prima di modificare un microprogetto](#lista-di-controllo-prima-di-modificare-un-microprogetto)
- **[9. Esempi di costruzione (microprogetto MSys_DF14)](#9-esempi-di-costruzione-microprogetto-msys-df14)**
    - [9.1 Esempio 1 - Query di selezione di servizio](#9-1-esempio-1-query-di-selezione-di-servizio)
    - [9.2 Esempio 2 - Form master con sottoform](#9-2-esempio-2-form-master-con-sottoform)
    - [9.3 Esempio 3 - Report con sotto-report](#9-3-esempio-3-report-con-sotto-report)
- **[10. Salvataggi di .git e .gitignore](#10-salvataggi-di-git-e-gitignore)**

**Indice alfabetico**

**0-9**
- [.git](#10-salvataggi-di-git-e-gitignore) - parola chiave, sezione: Salvataggi di .git e .gitignore
- [20_LOG](#4-navigatore-e-salvataggi) - parola chiave, sezione: Navigatore e salvataggi
- [32 bit](#1-solo-a-64-bit) - parola chiave, sezione: Solo a 64 bit
- [64 bit](#1-solo-a-64-bit) - parola chiave, sezione: Solo a 64 bit
- [64 caratteri](#2-nomi-codici-e-struttura) - parola chiave, sezione: Nomi e struttura

**A**
- [A](#navigatore-principale-opzioni-e-uso) - parola chiave, sezione: Navigatore principale: opzioni e uso
- [AA_SALVATAGGI](#10-salvataggi-di-git-e-gitignore) - parola chiave, sezione: Salvataggi di .git e .gitignore
- [Access chiuso](#4-navigatore-e-salvataggi) - parola chiave, sezione: Navigatore e salvataggi
- [albero](#2-nomi-codici-e-struttura) - parola chiave, sezione: Nomi e struttura
- [alfabetico](#11-indice-delle-regole-generato) - parola chiave, sezione: Indice finale
- [allinea](#7-allineamento-dopo-ogni-modifica) - parola chiave, sezione: Allineamento dopo ogni modifica
- [Allineamento dopo ogni modifica](#7-allineamento-dopo-ogni-modifica) - sezione

**C**
- [C](#navigatore-principale-opzioni-e-uso) - parola chiave, sezione: Navigatore principale: opzioni e uso
- [casa](#navigatore-principale-opzioni-e-uso) - parola chiave, sezione: Navigatore principale: opzioni e uso
- [cestino](#4-navigatore-e-salvataggi) - parola chiave, sezione: Navigatore e salvataggi
- [Codice in testo e hash](#3-codice-in-testo-e-hash) - sezione
- [codici](#2-nomi-codici-e-struttura) - parola chiave, sezione: Nomi e struttura
- [collaudo](#1-solo-a-64-bit) - parola chiave, sezione: Solo a 64 bit
- [commit](#6-git) - parola chiave, sezione: Git

**D**
- [Description](#2-nomi-codici-e-struttura) - parola chiave, sezione: Nomi e struttura
- [detail](#2-nomi-codici-e-struttura) - parola chiave, sezione: Nomi e struttura
- [DF](#2-nomi-codici-e-struttura) - parola chiave, sezione: Nomi e struttura
- [DF14](#9-esempi-di-costruzione-microprogetto-msys-df14) - parola chiave, sezione: Esempi di costruzione
- [dipendenze](#8-regole-generali-r1-r9) - parola chiave, sezione: Regole generali R1-R9

**E**
- [Esempi di costruzione (microprogetto MSys_DF14)](#9-esempi-di-costruzione-microprogetto-msys-df14) - sezione
- [esempio](#9-esempi-di-costruzione-microprogetto-msys-df14) - parola chiave, sezione: Esempi di costruzione
- [Esempio 1 - Query di selezione di servizio](#9-1-esempio-1-query-di-selezione-di-servizio) - paragrafo
- [Esempio 2 - Form master con sottoform](#9-2-esempio-2-form-master-con-sottoform) - paragrafo
- [Esempio 3 - Report con sotto-report](#9-3-esempio-3-report-con-sotto-report) - paragrafo
- [esito](#navigatore-principale-opzioni-e-uso) - parola chiave, sezione: Navigatore principale: opzioni e uso
- [estrazione](#2-nomi-codici-e-struttura) - parola chiave, sezione: Nomi e struttura

**F**
- [filtri](#2-nomi-codici-e-struttura) - parola chiave, sezione: Nomi e struttura
- [fine riga](#3-codice-in-testo-e-hash) - parola chiave, sezione: Codice in testo e hash
- [Flusso di lavoro](#2-5-flusso-di-lavoro) - paragrafo
- [form](#9-esempi-di-costruzione-microprogetto-msys-df14) - parola chiave, sezione: Esempi di costruzione

**G**
- [G](#navigatore-principale-opzioni-e-uso) - parola chiave, sezione: Navigatore principale: opzioni e uso
- [genera_master_plan](#5-master-plan-e-file-generati) - parola chiave, sezione: Master plan e file generati
- [generati](#5-master-plan-e-file-generati) - parola chiave, sezione: Master plan e file generati
- [git](#6-git) - parola chiave, sezione: Git
- [GitHub](#7-allineamento-dopo-ogni-modifica) - parola chiave, sezione: Allineamento dopo ogni modifica
- [gitignore](#10-salvataggi-di-git-e-gitignore) - parola chiave, sezione: Salvataggi di .git e .gitignore

**H**
- [hash](#3-codice-in-testo-e-hash) - parola chiave, sezione: Codice in testo e hash
- [hash](#7-allineamento-dopo-ogni-modifica) - parola chiave, sezione: Allineamento dopo ogni modifica
- [html](#5-master-plan-e-file-generati) - parola chiave, sezione: Master plan e file generati

**I**
- [indice](#11-indice-delle-regole-generato) - parola chiave, sezione: Indice finale
- [Indice e parole chiave](#0-indice-e-parole-chiave) - sezione

**L**
- [L](#navigatore-principale-opzioni-e-uso) - parola chiave, sezione: Navigatore principale: opzioni e uso
- [Librerie di sistema (07_DLL)](#librerie-di-sistema-07-dll) - paragrafo
- [Lista di controllo prima di modificare un microprogetto](#lista-di-controllo-prima-di-modificare-un-microprogetto) - paragrafo
- [livelli](#7-allineamento-dopo-ogni-modifica) - parola chiave, sezione: Allineamento dopo ogni modifica
- [log](#4-navigatore-e-salvataggi) - parola chiave, sezione: Navigatore e salvataggi
- [log delle funzioni](#navigatore-principale-opzioni-e-uso) - parola chiave, sezione: Navigatore principale: opzioni e uso
- [LongPtr](#1-solo-a-64-bit) - parola chiave, sezione: Solo a 64 bit

**M**
- [M](#navigatore-principale-opzioni-e-uso) - parola chiave, sezione: Navigatore principale: opzioni e uso
- [manifest](#3-codice-in-testo-e-hash) - parola chiave, sezione: Codice in testo e hash
- [master](#2-nomi-codici-e-struttura) - parola chiave, sezione: Nomi e struttura
- [master plan](#5-master-plan-e-file-generati) - parola chiave, sezione: Master plan e file generati
- [master plan](#7-allineamento-dopo-ogni-modifica) - parola chiave, sezione: Allineamento dopo ogni modifica
- [Master plan e file generati](#5-master-plan-e-file-generati) - sezione
- [mdb](#3-codice-in-testo-e-hash) - parola chiave, sezione: Codice in testo e hash
- [menu](#5-master-plan-e-file-generati) - parola chiave, sezione: Master plan e file generati
- [menu del navigatore](#navigatore-principale-opzioni-e-uso) - parola chiave, sezione: Navigatore principale: opzioni e uso
- [metadati](#10-salvataggi-di-git-e-gitignore) - parola chiave, sezione: Salvataggi di .git e .gitignore
- [MSYS_NUOVA](#4-navigatore-e-salvataggi) - parola chiave, sezione: Navigatore e salvataggi
- [MSYS_OLD](#4-navigatore-e-salvataggi) - parola chiave, sezione: Navigatore e salvataggi

**N**
- [navigatore](#4-navigatore-e-salvataggi) - parola chiave, sezione: Navigatore e salvataggi
- [Navigatore e salvataggi](#4-navigatore-e-salvataggi) - sezione
- [navigatore principale](#navigatore-principale-opzioni-e-uso) - parola chiave, sezione: Navigatore principale: opzioni e uso
- [NAVIGATORE PRINCIPALE: opzioni e uso](#navigatore-principale-opzioni-e-uso) - paragrafo
- [Navigatori: regole (da rispettare a ogni modifica o nuovo progetto)](#navigatori-regole-da-rispettare-a-ogni-modifica-o-nuovo-progetto) - paragrafo
- [nomi](#2-nomi-codici-e-struttura) - parola chiave, sezione: Nomi e struttura
- [Nomi, codici e struttura](#2-nomi-codici-e-struttura) - sezione

**O**
- [OBJECT](#3-codice-in-testo-e-hash) - parola chiave, sezione: Codice in testo e hash
- [operazioni collettive](#8-regole-generali-r1-r9) - parola chiave, sezione: Regole generali R1-R9
- [opzioni](#navigatore-principale-opzioni-e-uso) - parola chiave, sezione: Navigatore principale: opzioni e uso

**P**
- [Progetto e microprogetto](#2-2-progetto-e-microprogetto) - paragrafo
- [proprietario](#8-regole-generali-r1-r9) - parola chiave, sezione: Regole generali R1-R9
- [PtrSafe](#1-solo-a-64-bit) - parola chiave, sezione: Solo a 64 bit
- [pull](#6-git) - parola chiave, sezione: Git
- [push](#6-git) - parola chiave, sezione: Git

**Q**
- [Qry](#2-nomi-codici-e-struttura) - parola chiave, sezione: Nomi e struttura
- [quattro codici](#2-nomi-codici-e-struttura) - parola chiave, sezione: Nomi e struttura
- [query](#9-esempi-di-costruzione-microprogetto-msys-df14) - parola chiave, sezione: Esempi di costruzione

**R**
- [R](#navigatore-principale-opzioni-e-uso) - parola chiave, sezione: Navigatore principale: opzioni e uso
- [R1](#8-regole-generali-r1-r9) - parola chiave, sezione: Regole generali R1-R9
- [R1 Responsabilita' e proprietario](#r1-responsabilita-e-proprietario) - paragrafo
- [R2](#8-regole-generali-r1-r9) - parola chiave, sezione: Regole generali R1-R9
- [R2 Dipendenze in una sola direzione](#r2-dipendenze-in-una-sola-direzione) - paragrafo
- [R3](#8-regole-generali-r1-r9) - parola chiave, sezione: Regole generali R1-R9
- [R3 Dati collegati, codice trasferito](#r3-dati-collegati-codice-trasferito) - paragrafo
- [R4](#8-regole-generali-r1-r9) - parola chiave, sezione: Regole generali R1-R9
- [R4 Classi della base comune (TB12)](#r4-classi-della-base-comune-tb12) - paragrafo
- [R5](#8-regole-generali-r1-r9) - parola chiave, sezione: Regole generali R1-R9
- [R5 Controllo prima dell'uso](#r5-controllo-prima-dell-uso) - paragrafo
- [R6](#8-regole-generali-r1-r9) - parola chiave, sezione: Regole generali R1-R9
- [R6 Documentazione di ogni microprogetto](#r6-documentazione-di-ogni-microprogetto) - paragrafo
- [R7](#8-regole-generali-r1-r9) - parola chiave, sezione: Regole generali R1-R9
- [R7 Nomi, 64 bit, salvataggi](#r7-nomi-64-bit-salvataggi) - paragrafo
- [R8](#8-regole-generali-r1-r9) - parola chiave, sezione: Regole generali R1-R9
- [R8 Servizi tra microprogetti](#r8-servizi-tra-microprogetti) - paragrafo
- [R9](#8-regole-generali-r1-r9) - parola chiave, sezione: Regole generali R1-R9
- [R9 Operazioni collettive](#r9-operazioni-collettive) - paragrafo
- [recovery](#4-navigatore-e-salvataggi) - parola chiave, sezione: Navigatore e salvataggi
- [Regole d'oro](#2-1-regole-d-oro) - paragrafo
- [Regole generali R1–R9](#8-regole-generali-r1-r9) - sezione
- [report](#9-esempi-di-costruzione-microprogetto-msys-df14) - parola chiave, sezione: Esempi di costruzione
- [ricostruzione](#4-navigatore-e-salvataggi) - parola chiave, sezione: Navigatore e salvataggi
- [riga di stato](#navigatore-principale-opzioni-e-uso) - parola chiave, sezione: Navigatore principale: opzioni e uso

**S**
- [S](#4-navigatore-e-salvataggi) - parola chiave, sezione: Navigatore e salvataggi
- [S](#navigatore-principale-opzioni-e-uso) - parola chiave, sezione: Navigatore principale: opzioni e uso
- [salvataggi](#4-navigatore-e-salvataggi) - parola chiave, sezione: Navigatore e salvataggi
- [salvataggi](#7-allineamento-dopo-ogni-modifica) - parola chiave, sezione: Allineamento dopo ogni modifica
- [Salvataggi di .git e .gitignore](#10-salvataggi-di-git-e-gitignore) - sezione
- [schema](#2-nomi-codici-e-struttura) - parola chiave, sezione: Nomi e struttura
- [Schema dei nomi v2 (proposta, da approvare)](#2-6-schema-dei-nomi-v2-proposta-da-approvare) - paragrafo
- [Schema del nome](#2-3-schema-del-nome) - paragrafo
- [servizi](#8-regole-generali-r1-r9) - parola chiave, sezione: Regole generali R1-R9
- [SI](#6-git) - parola chiave, sezione: Git
- [Solo a 64 bit](#1-solo-a-64-bit) - sezione
- [sommario](#11-indice-delle-regole-generato) - parola chiave, sezione: Indice finale
- [sommario gerarchico](#11-indice-delle-regole-generato) - parola chiave, sezione: Indice finale
- [sottoform](#9-esempi-di-costruzione-microprogetto-msys-df14) - parola chiave, sezione: Esempi di costruzione
- [Stato del lavoro: ATTIVE, ESEGUITE (DONE), TODO](#stato-del-lavoro-attive-eseguite-done-todo) - paragrafo
- [sublime](#3-codice-in-testo-e-hash) - parola chiave, sezione: Codice in testo e hash

**T**
- [Tabelle](#2-4-tabelle) - paragrafo
- [tabelle](#2-nomi-codici-e-struttura) - parola chiave, sezione: Nomi e struttura
- [TB](#2-nomi-codici-e-struttura) - parola chiave, sezione: Nomi e struttura
- [Tbl](#2-nomi-codici-e-struttura) - parola chiave, sezione: Nomi e struttura
- [testo](#3-codice-in-testo-e-hash) - parola chiave, sezione: Codice in testo e hash

**U**
- [ufficio](#navigatore-principale-opzioni-e-uso) - parola chiave, sezione: Navigatore principale: opzioni e uso
- [uso](#navigatore-principale-opzioni-e-uso) - parola chiave, sezione: Navigatore principale: opzioni e uso
- [UT](#2-nomi-codici-e-struttura) - parola chiave, sezione: Nomi e struttura

**V**
- [VBA7](#1-solo-a-64-bit) - parola chiave, sezione: Solo a 64 bit
- [voci](#navigatore-principale-opzioni-e-uso) - parola chiave, sezione: Navigatore principale: opzioni e uso

**W**
- [Win64](#1-solo-a-64-bit) - parola chiave, sezione: Solo a 64 bit

**Z**
- [Z](#4-navigatore-e-salvataggi) - parola chiave, sezione: Navigatore e salvataggi
