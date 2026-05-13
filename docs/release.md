# Release

## Local DMG

```bash
scripts/package-dmg.sh
```

The output is:

```text
build/package/AIUsageTracker-<version>.dmg
```

For example, `build/package/AIUsageTracker-0.3.0.dmg`. The script reads `MARKETING_VERSION` from `project.yml`.

An older `AIUsageTracker.dmg` in the same folder was from a previous packaging layout; always use the **versioned** file after running the script, or re-run the script after pulling changes.

This DMG is useful for local testing and direct sharing.

Each run performs a clean **Release** build (Derived Data for packaging is deleted first) and writes **`build/package/AIUsageTracker-<MARKETING_VERSION>.dmg`** (version comes from `project.yml`).

When you mount the disk image, you should see **`AIUsageTracker.app`** at the root of the volume—not a bare **`Contents`** folder (that would mean the `.app` wrapper was stripped). Drag **`AIUsageTracker.app`** into `/Applications`.

## Public distribution

For broad distribution, use an Apple Developer ID certificate and notarize the app:

1. Configure a Developer Team in Xcode.
2. Register the bundle identifiers:
   - `com.zer0.aiusagetracker`
   - `com.zer0.aiusagetracker.widget`
3. Enable the App Group if you want signed shared-container storage:
   - `group.com.zer0.aiusagetracker`
4. Archive/sign the app.
5. Notarize the signed artifact with Apple.

Without notarization, macOS Gatekeeper may warn users when opening the app.
