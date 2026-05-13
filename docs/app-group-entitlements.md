# App Group entitlements

The project keeps the App Group entitlement out of the default entitlement files so local builds and unsigned DMG packaging work without an Apple Developer Team.

App Sandbox stays enabled for both the app and widget targets through `ENABLE_APP_SANDBOX: YES` in `project.yml`. Keep that setting on: WidgetKit may refuse to register the extension if the built app extension is not sandboxed.

For a fully signed build, add this entitlement to both the app and widget targets after registering the App Group in Apple Developer:

```xml
<key>com.apple.security.application-groups</key>
<array>
  <string>group.com.zer0.codexusage</string>
</array>
```

The runtime code already tries `group.com.zer0.codexusage` first and falls back to local development storage when the App Group is not available.
