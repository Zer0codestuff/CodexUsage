# Conversazione export — AI Usage Tracker macOS App + Widget

Data export: 2026-05-12 19:16 CEST

> Nota: questo file è un export narrativo/riassuntivo della conversazione e del lavoro svolto. Non è un log byte-per-byte di ogni messaggio, ma contiene il contesto, le decisioni tecniche, i comandi/verifiche principali e lo stato finale del progetto.

## Obiettivo iniziale

Zer0 ha chiesto come creare widget su macOS e poi ha definito un obiettivo concreto: creare un'app macOS con widget per monitorare l'usage/quota di Codex, con una UI curata simile a una piccola dashboard scura.

L'app doveva essere:

- nativa macOS;
- universale, quindi funzionante su qualunque Mac compatibile;
- non legata a path hardcoded del Mac corrente;
- dotata di widget desktop/Notification Center;
- capace di leggere la quota Codex da uno script locale quando presente;
- progettata in modo che il widget mostri snapshot già salvati, invece di eseguire comandi shell direttamente.

## Prima spiegazione: come funzionano i widget macOS

È stato spiegato che su macOS ci sono tre strade principali:

1. Usare widget già esistenti tramite il sistema macOS.
2. Creare un widget nativo con Xcode, SwiftUI e WidgetKit.
3. Usare alternative più semplici/meno native come Übersicht, SwiftBar/xbar o Raycast.

Per questo progetto è stata scelta la strada nativa:

```text
SwiftUI macOS app + WidgetKit extension
```

Motivo: è la soluzione più integrata con macOS e la più adatta a un widget vero.

## UI desiderata

Dopo aver analizzato lo screenshot fornito nella conversazione, la UI target è stata descritta così:

- tema scuro/nero;
- card compatta;
- dashboard tipo “tiny widget”;
- due sezioni principali:
  - Current;
  - Weekly;
- percentuali quota;
- barre di progresso;
- timer di reset;
- footer/status tipo `* Musing...`;
- possibile icona pixel-art/retro.

## Architettura consigliata

È stata proposta questa architettura:

```text
Provider quota
  ↓
macOS app SwiftUI
  ↓
Parser
  ↓
CodexQuotaSnapshot
  ↓
Shared storage
  ↓
WidgetKit widget
```

Principio fondamentale:

- l'app macOS legge e aggiorna i dati;
- il widget legge soltanto uno snapshot già salvato;
- il widget non deve eseguire direttamente script shell o operazioni pesanti.

Questo perché WidgetKit su macOS non è pensato per aggiornamenti realtime o per eseguire task pesanti dentro il widget.

## Fonte dati quota Codex

La fonte dati predefinita individuata è lo script locale:

```text
~/Library/Application Support/AIUsageTracker/codex-quota.py
```

Output atteso:

```text
Codex quota: session 46% (reset 05-12 12:07); weekly 78% (reset 05-15 19:44)
```

Durante la conversazione sono stati letti valori reali di quota, ad esempio:

```text
Codex quota: session 97% (reset 05-12 23:23); weekly 72% (reset 05-15 19:44)
```

e successivamente:

```text
Codex quota: session 80% (reset 05-12 23:23); weekly 69% (reset 05-15 19:44)
```

Questi valori sono solo stato operativo e non contengono segreti.

## Piano dettagliato creato

È stato creato un piano autonomo dettagliato per lo sviluppo dell'app e del widget, salvato in:

```text
(planning notes — historical path omitted)
```

Il piano prevedeva:

1. Preparare Xcode completo.
2. Creare progetto Xcode app + widget.
3. Configurare App Group.
4. Aggiungere modello quota.
5. Implementare resolver date reset.
6. Implementare parser output quota.
7. Implementare storage condiviso.
8. Implementare resolver provider universale.
9. Implementare shell provider runner.
10. Collegare refresher + view model.
11. Creare UI app.
12. Creare timeline provider widget.
13. Creare componenti visuali widget.
14. Aggiungere formatting `Resets in 1h 22m`.
15. Aggiungere launch at login in una fase successiva.
16. Aggiungere menu bar companion in una fase successiva.
17. Aggiungere deep link refresh da widget in una fase successiva.
18. Configurare build universale Intel + Apple Silicon.
19. Scrivere documentazione/onboarding.
20. Verifica finale con screenshot.

## Setup Xcode

All'inizio era installato solo Command Line Tools:

```text
/Library/Developer/CommandLineTools
```

e `xcodebuild` non era utilizzabile per creare app macOS + WidgetKit.

È stata avviata l'installazione di Xcode tramite Mac App Store CLI (`mas`). Durante il processo macOS ha richiesto Touch ID/password locale. È stato chiarito che:

- Touch ID non può essere bypassato da remoto;
- la password non deve essere scritta in chat;
- l'approvazione va fatta localmente sul Mac.

Successivamente Xcode è risultato installato e selezionato correttamente:

```text
/Applications/Xcode.app/Contents/Developer
Xcode 26.5
Build version 17F42
```

È stato poi eseguito il primo setup Xcode:

```bash
xcodebuild -runFirstLaunch
```

## Creazione progetto

È stato creato il repository:

```text
/Users/gabrielemonni/Developer/AIUsageTracker
```

È stato usato XcodeGen per generare il progetto Xcode. Poiché Homebrew inizialmente era bloccato dalla licenza Xcode, XcodeGen è stato installato localmente scaricando il binario release GitHub in:

```text
/Users/gabrielemonni/.local/bin/xcodegen
```

Il progetto generato è:

```text
/Users/gabrielemonni/Developer/AIUsageTracker/AIUsageTracker.xcodeproj
```

## Struttura progetto creata

File e cartelle principali:

```text
AIUsageTracker/
  AIUsageTrackerApp.swift
  Info.plist
  AIUsageTracker.entitlements
  AppState/
    CodexQuotaRefresher.swift
    AIUsageTrackerViewModel.swift
  Providers/
    ProviderCommandResolver.swift
    QuotaProvider.swift
    ShellQuotaProvider.swift
  Shared/
    CodexQuotaParser.swift
    CodexQuotaSnapshot.swift
    CodexQuotaStore.swift
    RelativeResetFormatter.swift
    ResetDateResolver.swift
  Views/
    ContentView.swift
    DashboardView.swift
    OnboardingView.swift
    SettingsView.swift

AIUsageTrackerWidget/
  AIUsageTrackerWidget.swift
  Info.plist
  AIUsageTrackerWidget.entitlements
  Theme/
    AIUsageTrackerTheme.swift
  Views/
    AIUsageTrackerWidgetView.swift
    FooterStatusView.swift
    PixelBotIcon.swift
    QuotaCardView.swift
    QuotaProgressBar.swift

AIUsageTrackerTests/
  CodexQuotaCoreTests.swift

docs/
  architecture.md
  provider-format.md
  conversation-export-2026-05-12.md

project.yml
README.md
.gitignore
```

## Componenti implementati

### Modello dati

È stato implementato `CodexQuotaSnapshot`, contenente dati come:

- percentuale sessione;
- percentuale settimanale;
- data reset sessione;
- data reset settimanale;
- ultimo aggiornamento;
- stato;
- provider name;
- raw output.

### Parser

È stato implementato `CodexQuotaParser`, capace di leggere output testuale come:

```text
Codex quota: session 46% (reset 05-12 12:07); weekly 78% (reset 05-15 19:44)
```

### Date resolver

È stato implementato `ResetDateResolver`, che risolve stringhe tipo:

```text
05-12 12:07
```

usando calendario/timezone dell'utente.

### Formatter timer reset

È stato implementato `RelativeResetFormatter`, per trasformare una data reset in stringhe compatte tipo:

```text
Reset in 1h 22m
```

### Provider universale

È stato implementato `ProviderCommandResolver`, che trova il provider predefinito da:

```text
FileManager.default.homeDirectoryForCurrentUser
```

quindi non usa path hardcoded come `/Users/gabrielemonni`.

Default provider:

```text
~/Library/Application Support/AIUsageTracker/codex-quota.py
```

È stata prevista anche una configurazione custom per provider alternativi.

### Shell runner

È stato implementato `ShellQuotaProvider`, responsabile di eseguire il comando provider e restituire stdout/stderr.

### Store snapshot

È stato implementato `CodexQuotaStore`, che salva lo snapshot in:

1. App Group UserDefaults:

```text
group.com.zer0.aiusagetracker
```

2. Fallback locale file-based:

```text
~/Library/Application Support/AIUsageTracker/snapshot.json
```

Il fallback è stato aggiunto perché senza una firma Apple Developer reale l'App Group può non essere pienamente attivo nelle build locali firmate ad-hoc.

### UI app

È stata implementata una UI SwiftUI con:

- dashboard;
- pulsante refresh;
- stato/errore;
- settings;
- onboarding.

### Widget

È stata implementata WidgetKit extension con:

- timeline provider;
- widget small/medium;
- tema dark;
- progress bar;
- card Current/Weekly;
- footer status;
- icona pixel-art/retro.

## Test implementati

È stata creata suite `CodexQuotaCoreTests` con 7 test, tra cui:

- parsing output standard;
- status low quota;
- rejection output malformato;
- reset date resolver;
- formatter reset relativo;
- roundtrip storage snapshot;
- provider resolver senza path hardcoded.

Risultato finale:

```text
7 tests, 0 failures
```

## Problemi incontrati e risolti

### 1. Xcode non pronto

Problema:

```text
xcodebuild requires Xcode
```

Risoluzione:

- installazione/selezione Xcode completo;
- esecuzione first launch setup.

### 2. Licenza Xcode

Homebrew/XcodeGen inizialmente bloccati dalla licenza Xcode.

Risoluzione:

- completato setup Xcode;
- installato XcodeGen localmente via release GitHub.

### 3. Test con modulo Swift incompatibile

Errore iniziale:

```text
Unable to resolve Swift module dependency to a compatible module: 'AIUsageTracker'
module built without '-enable-testing'
```

Risoluzione:

- configurato `ENABLE_TESTABILITY = YES` in Debug;
- test target adattato per includere direttamente i file core `Shared` e `Providers`.

### 4. Build universale

È stato configurato:

```text
ONLY_ACTIVE_ARCH = YES in Debug
ONLY_ACTIVE_ARCH = NO in Release
```

Così i test locali sono veloci su architettura corrente, mentre Release produce un'app universale.

## Verifiche eseguite

### Test

Comando:

```bash
xcodebuild test -scheme AIUsageTracker -destination 'platform=macOS,arch=arm64'
```

Risultato:

```text
** TEST SUCCEEDED **
Executed 7 tests, with 0 failures
```

### Build Release universale

Comando:

```bash
xcodebuild build -scheme AIUsageTracker -configuration Release -destination 'generic/platform=macOS'
```

Risultato:

```text
** BUILD SUCCEEDED **
```

### Verifica architetture

Comando:

```bash
lipo -info ~/Library/Developer/Xcode/DerivedData/AIUsageTracker-*/Build/Products/Release/AIUsageTracker.app/Contents/MacOS/AIUsageTracker
```

Risultato:

```text
Architectures in the fat file are: x86_64 arm64
```

Quindi l'app Release è universale per Intel e Apple Silicon.

## Screenshot/verifica visuale

È stata avviata l'app buildata localmente ed è stato catturato uno screenshot:

```text
/tmp/aiusagetracker-app.png
```

Lo screenshot mostrava l'app AI Usage Tracker aperta con la dashboard.

## Commit Git

È stato inizializzato un repository Git in:

```text
/Users/gabrielemonni/Developer/AIUsageTracker
```

Commit creato:

```text
c1c5c1e Initial AI Usage Tracker macOS app and widget
```

## Stato finale al momento dell'export

Completato:

- progetto Xcode generato;
- app SwiftUI creata;
- widget WidgetKit creato;
- parser quota implementato;
- provider resolver universale implementato;
- shell provider implementato;
- storage snapshot implementato;
- fallback storage implementato;
- UI dashboard implementata;
- UI widget implementata;
- test implementati e passati;
- build Release passata;
- build universale verificata;
- repo Git inizializzato e commit creato.

Da fare in una fase successiva:

- configurare Apple Developer Team reale in Xcode;
- abilitare App Group capability lato Apple Developer portal se necessario;
- testare il widget installato nel Notification Center/Desktop;
- rifinire UI dopo anteprima reale su macOS;
- aggiungere menu bar companion;
- aggiungere launch at login;
- eventuale packaging `.dmg` o `.zip` firmato/notarizzato.

## Comandi utili futuri

Aprire progetto:

```bash
open /Users/gabrielemonni/Developer/AIUsageTracker/AIUsageTracker.xcodeproj
```

Rigenerare progetto:

```bash
cd /Users/gabrielemonni/Developer/AIUsageTracker
~/.local/bin/xcodegen generate
```

Eseguire test:

```bash
cd /Users/gabrielemonni/Developer/AIUsageTracker
xcodebuild test -scheme AIUsageTracker -destination 'platform=macOS,arch=arm64'
```

Build Release universale:

```bash
cd /Users/gabrielemonni/Developer/AIUsageTracker
xcodebuild build -scheme AIUsageTracker -configuration Release -destination 'generic/platform=macOS'
```

Verificare architetture:

```bash
lipo -info ~/Library/Developer/Xcode/DerivedData/AIUsageTracker-*/Build/Products/Release/AIUsageTracker.app/Contents/MacOS/AIUsageTracker
```

Leggere quota Codex corrente:

```bash
~/Library/Application Support/AIUsageTracker/codex-quota.py
```

## Riassunto breve

È stata progettata e realizzata una prima versione MVP di una app macOS universale chiamata **AI Usage Tracker**, con widget WidgetKit, per visualizzare la quota Codex in una dashboard scura. Il progetto è buildabile, testato, committato in Git e pronto per la fase successiva di firma Apple Developer, test widget reale e polish visuale.
