# Codex Usage

Native universal macOS app + WidgetKit widget for visualizing Codex quota usage.

## What it does

- Reads quota data from the current user's Codex/Hermes quota provider.
- Displays a dark compact dashboard in the macOS app.
- Ships a WidgetKit extension with small/medium dark quota widgets.
- Builds as a universal macOS binary: `arm64` + `x86_64`.

## Provider discovery

By default the app looks for:

```text
~/.hermes/scripts/codex-quota.py
```

The path is resolved from the current user's home directory. No username is hardcoded.
A custom provider command can be configured in app settings.

Expected text output:

```text
Codex quota: session 46% (reset 05-12 12:07); weekly 78% (reset 05-15 19:44)
```

## Shared snapshot storage

The app saves the latest parsed quota snapshot in two places:

1. App Group UserDefaults: `group.com.zer0.codexusage`
2. Portable fallback file: `~/Library/Application Support/CodexUsage/snapshot.json`

The fallback keeps local development usable even without a paid Apple Developer signing identity.
For a polished distributable build, configure a real Developer Team and enable the App Group capability for both the app and widget targets.

## Development

Generate the Xcode project:

```bash
~/.local/bin/xcodegen generate
```

Run tests:

```bash
xcodebuild test -scheme CodexUsage -destination 'platform=macOS,arch=arm64'
```

Build a universal release app:

```bash
xcodebuild build -scheme CodexUsage -configuration Release -destination 'generic/platform=macOS'
```

Verify architectures:

```bash
lipo -info ~/Library/Developer/Xcode/DerivedData/CodexUsage-*/Build/Products/Release/CodexUsage.app/Contents/MacOS/CodexUsage
```
