# AI Usage Tracker

Native macOS app + WidgetKit desktop widgets for visualizing Codex and Claude Code quota usage.

The product display name is **AI Usage Tracker**. Internal Xcode targets and bundle identifiers still use the `CodexUsage` name for backwards compatibility with existing snapshot storage and app-group entitlements.

Codex Usage is designed around a simple rule: the macOS app refreshes quota data, then the widgets render the latest stored snapshot. Widgets never run shell commands directly.

## What it does

- Reads quota data from the current user's Codex/Hermes or Claude Code quota provider.
- Displays a dark compact dashboard in the macOS app.
- Ships square, rectangular, and large WidgetKit widgets.
- Uses provider-specific visual themes for Codex and Claude Code.
- Builds as a universal macOS binary: `arm64` + `x86_64`.

## Install

Download or build the DMG, drag `CodexUsage.app` to `/Applications` (it will appear in Finder as **AI Usage Tracker**), then open the app once. In macOS widget editing mode, search for `AI Usage Tracker` and add the widget to the desktop.

If the widget does not appear immediately, open the app once and wait a few seconds. macOS can cache WidgetKit extension registration.

If macOS still does not list it, quit and reopen the app after installing the latest DMG. Development builds must keep App Sandbox enabled for the widget extension so WidgetKit registers it. The main app intentionally stays unsandboxed in local builds so it can read quota scripts under `~/.hermes`.

## Provider discovery

In Settings, choose one of the supported providers:

- Codex: reads the current user's Hermes/Codex provider script.
- Claude Code: reads a Claude provider script when present, then falls back to `ccusage --json` if that command is installed.
- Custom: runs a user-supplied shell command.

Default provider paths:

```text
~/.hermes/scripts/codex-quota.py
~/.hermes/scripts/claude-quota.py
```

Paths are resolved from the current user's home directory. No username is hardcoded.

Expected text output:

```text
Codex quota: session 46% (reset 05-12 12:07); weekly 78% (reset 05-15 19:44)
Claude Code usage: current 50% (reset 05-12 12:07); weekly 11% (reset 05-15 19:44)
```

Expected JSON output:

```json
{
  "currentPercent": 50,
  "weeklyPercent": 11,
  "currentResetAt": "2026-05-12T12:07:00+02:00",
  "weeklyResetAt": "2026-05-15T19:44:00+02:00"
}
```

## Shared snapshot storage

The app saves the latest parsed quota snapshot in the best available shared location:

1. App Group UserDefaults/container: `group.com.zer0.codexusage`, when a signed build enables the App Group entitlement.
2. Portable fallback file: `~/Library/Application Support/CodexUsage/snapshot.json`, used for local development and simple unsigned/ad-hoc builds.

The fallback keeps local development usable even without a paid Apple Developer signing identity. For a polished distributable build, configure a real Developer Team and enable the App Group capability for both the app and widget targets. See `docs/app-group-entitlements.md`.

## Development

Requirements:

- macOS 14 or newer
- Xcode
- XcodeGen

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

Create a simple DMG:

```bash
scripts/package-dmg.sh
```

The simple DMG is intended for local sharing/testing. For broad distribution, sign and notarize the app with a Developer ID certificate.

Verify architectures:

```bash
lipo -info ~/Library/Developer/Xcode/DerivedData/CodexUsage-*/Build/Products/Release/CodexUsage.app/Contents/MacOS/CodexUsage
```

## Distribution status

The project can build and package a universal DMG locally. Public distribution still needs:

- Apple Developer ID signing
- notarization
- App Group entitlement enabled in the Apple Developer portal for signed builds

The Codex visual assets in this repository were supplied by the project owner.
