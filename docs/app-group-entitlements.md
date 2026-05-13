# App Group entitlements

The project keeps the App Group entitlement out of the default entitlement files so local builds and unsigned DMG packaging work without an Apple Developer Team.

App Sandbox stays enabled for the widget target through `ENABLE_APP_SANDBOX: YES` in `project.yml`. Keep that setting on: WidgetKit may refuse to register the extension if the built app extension is not sandboxed.

The main app intentionally stays unsandboxed for local/ad-hoc builds so it can execute quota provider scripts and shell helpers (for example `ccusage`) without embedding those tools inside the sandbox. A fully sandboxed public build would need a user-selected security-scoped provider script or a helper/service architecture instead of arbitrary filesystem access.

For a fully signed build, add this entitlement to both the app and widget targets after registering the App Group in Apple Developer:

```xml
<key>com.apple.security.application-groups</key>
<array>
  <string>group.com.zer0.aiusagetracker</string>
</array>
```

The runtime code already tries `group.com.zer0.aiusagetracker` first and falls back to local development storage when the App Group is not available.
