# Release

## Local DMG

```bash
scripts/package-dmg.sh
```

The output is:

```text
build/package/CodexUsage.dmg
```

This DMG is useful for local testing and direct sharing.

## Public distribution

For broad distribution, use an Apple Developer ID certificate and notarize the app:

1. Configure a Developer Team in Xcode.
2. Register the bundle identifiers:
   - `com.zer0.codexusage`
   - `com.zer0.codexusage.widget`
3. Enable the App Group if you want signed shared-container storage:
   - `group.com.zer0.codexusage`
4. Archive/sign the app.
5. Notarize the signed artifact with Apple.

Without notarization, macOS Gatekeeper may warn users when opening the app.
