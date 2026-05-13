# Resoconto sessione — da incollare / rileggere in una nuova sessione Codex

Documento di hand-off sullo stato del progetto e sul lavoro svolto in chat (AI Usage Tracker / AIUsageTracker).

---

## Contesto progetto

Repository: **AIUsageTracker** (nome tecnico Xcode/target). Prodotto utente: **AI Usage Tracker** — app macOS nativa + estensione WidgetKit per mostrare quota **Codex** e **Claude Code**. L’app aggiorna lo snapshot su disco/App Group; i widget **non** eseguono shell.

- Bundle ID app: `com.zer0.aiusagetracker`, widget: `com.zer0.aiusagetracker.widget`
- App Group (quando abilitato): `group.com.zer0.aiusagetracker`
- Fallback snapshot: `~/Library/Application Support/AIUsageTracker/snapshot.json`
- Progetto Xcode generato da **`project.yml`** + **XcodeGen** (`~/.local/bin/xcodegen generate`)

---

## Nome app e bundle su disco

- **`CFBundleDisplayName`** / **`CFBundleName`**: "AI Usage Tracker" (`AIUsageTracker/Info.plist`)
- **`PRODUCT_NAME`**: **`AIUsageTracker`** → il file è **`AIUsageTracker.app`** (evita spazi nel nome bundle e problemi di firma)
- Eseguibile interno: **`AIUsageTracker`** (non più `AIUsageTracker`)
- Widget gallery: `AIUsageTrackerWidget.swift` → `configurationDisplayName("AI Usage Tracker")`
- Test host in **`project.yml`**: `TEST_HOST` punta a `AIUsageTracker.app/.../AIUsageTracker`

---

## UI / temi widget e dashboard

- Sfondo **nero**; tema **Codex** (nuvola + gradient viola/blu) vs **Claude** (pixel “monster”, barre **arancio** per Current e **lime** per Weekly, footer stile `✦ Musing…` monospace).
- **`UsageVisualTheme`** in `AIUsageTrackerWidget/Theme/AIUsageTrackerTheme.swift`: `kind` `.codex` / `.claude`, gradienti separati per current/weekly (`currentProgressGradient`, `weeklyProgressGradient`).
- **`AIUsageTrackerWidgetView.swift`**: layout **small** compatto; **medium** con colonna sinistra (icona + titoli + pill “last updated”) e due card impilate a destra; **large** con `Spacer` per centratura verticale.
- **`QuotaCardView`**, **`QuotaProgressBar`**, **`FooterStatusView`**, **`PixelBotIcon`** aggiornati di conseguenza.
- **`DashboardView.swift`** (app): parità visiva con widget, `DashboardTheme`, icone cloud vs monster.

---

## Tema Claude vs selezione provider

Il tema non poteva aggiornarsi affidandosi solo a `providerName` nello snapshot.

- Aggiunto **`themeVariantRaw`** opzionale in **`CodexQuotaSnapshot`** (`AIUsageTracker/Shared/CodexQuotaSnapshot.swift`): valori `"codex"` / `"claude"` / `"custom"` da Impostazioni.
- **`prefersClaudeChrome`**: prima legge `themeVariantRaw`, poi fallback su `providerName` che contiene `"claude"`.
- **`CodexQuotaRefresher`**: dopo fetch, `withThemeVariantRaw(resolver.selectedProviderKind().rawValue)`; **`persistThemeSelection(_:)`** aggiorna snapshot + `WidgetCenter.reloadAllTimelines()` al cambio picker.
- **`AIUsageTrackerViewModel.saveProviderSelection()`**: salva scelta → `persistThemeSelection` → `refreshNow()`.
- Widget: tema da **`data.prefersClaudeChrome`**.

---

## Rimozione Hermes / percorsi provider autonomi

**Nessun** riferimento a `~/.hermes` nel codice/documentazione operativa attuale.

- **`ProviderCommandResolver.swift`**: script sotto **`~/Library/Application Support/AIUsageTracker/`**
  - **Codex**: primo leggibile tra `codex-quota.py`, `codex-quota.sh`, `codex-quota`
  - **Claude**: stesso schema per `claude-quota.*`, altrimenti **`ccusage --json`** via `/bin/zsh`
- API pubbliche: `applicationSupportDirectory`, `preferredCodexQuotaScriptURL`, `preferredClaudeQuotaScriptURL`
- **`CodexQuotaParser`**: default `providerName` **`"Codex"`** (non più `"Hermes"`)

---

## Icona app

- Asset generati da **`scripts/generate-app-icon.swift`** → `AIUsageTracker/Resources/Assets.xcassets/AppIcon.appiconset/`

---

## Packaging DMG

- Script: **`scripts/package-dmg.sh`**
- Output: **`build/package/AIUsageTracker-<MARKETING_VERSION>.dmg`** (versione da **`project.yml`**)
- Clean Release + Derived Data packaging ripulito a ogni run.
- **Copia bundle**: `STAGED_APP="$STAGING_DIR/$(basename "$APP_PATH")"` + `ditto "$APP_PATH" "$STAGED_APP"` così sul DMG compare **`AIUsageTracker.app`**, non una cartella **`Contents`** isolata.
- Volume: `-volname "AI Usage Tracker"`
- Dettagli: **`docs/release.md`**

---

## Installazione

- In **`/Applications`** va **`AIUsageTracker.app`**; rimuovere vecchi **`AIUsageTracker.app`** se presenti.

---

## Comandi utili

```bash
~/.local/bin/xcodegen generate
xcodebuild build test -scheme AIUsageTracker -destination 'platform=macOS,arch=arm64'
scripts/package-dmg.sh
```

---

## File principali (indice rapido)

| Area | Path |
|------|------|
| Widget UI | `AIUsageTrackerWidget/Views/*.swift`, `Theme/AIUsageTrackerTheme.swift` |
| App UI | `AIUsageTracker/Views/DashboardView.swift`, `SettingsView.swift` |
| Snapshot / store | `AIUsageTracker/Shared/CodexQuotaSnapshot.swift`, `CodexQuotaStore.swift`, `CodexQuotaParser.swift` |
| Provider | `AIUsageTracker/Providers/ProviderCommandResolver.swift`, `ShellQuotaProvider.swift` |
| Refresh / VM | `AIUsageTracker/AppState/CodexQuotaRefresher.swift`, `AIUsageTrackerViewModel.swift` |
| Progetto | `project.yml`, `AIUsageTracker/Info.plist`, `AIUsageTrackerWidget/Info.plist` |
| DMG | `scripts/package-dmg.sh`, `docs/release.md` |

---

## Note per sessioni future

- Dopo cambi importanti: aggiornare **`MARKETING_VERSION`** / **`CURRENT_PROJECT_VERSION`** in **`project.yml`** e rigenerare il DMG.
- Tema Claude errato: controllare **`themeVariantRaw`** in `snapshot.json` e il flusso **`persistThemeSelection`**.
- Codex senza script in Application Support → resolver `nil` finché non si aggiunge script o **Custom**.
