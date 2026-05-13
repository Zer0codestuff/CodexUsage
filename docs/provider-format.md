# Provider Format

AI Usage Tracker supports provider commands that print quota information to stdout. It can render Codex and Claude Code with distinct widget themes, but both providers normalize into the same snapshot shape.

## Primary supported text output

```text
Codex quota: session 46% (reset 05-12 12:07); weekly 78% (reset 05-15 19:44)
Claude Code usage: current 50% (reset 05-12 12:07); weekly 11% (reset 05-15 19:44)
```

Parsed fields:

- `sessionPercent`: `46`, or `currentPercent`: `50` for Claude-style output
- `sessionReset`: `05-12 12:07`, resolved in the user's current calendar/timezone
- `weeklyPercent`: `78`
- `weeklyReset`: `05-15 19:44`, resolved in the user's current calendar/timezone

## Default providers

Scripts live under the current user’s Application Support folder for this app:

```text
~/Library/Application Support/AIUsageTracker/codex-quota.py
~/Library/Application Support/AIUsageTracker/codex-quota.sh
~/Library/Application Support/AIUsageTracker/codex-quota
```

The app picks the **first readable file** in that order for **Codex**. If none exist, it also checks for an executable `codex-quota` on `PATH` (including common Homebrew locations).

For **Claude Code**, it checks:

```text
~/Library/Application Support/AIUsageTracker/claude-quota.py
~/Library/Application Support/AIUsageTracker/claude-quota.sh
~/Library/Application Support/AIUsageTracker/claude-quota
```

If none exist, it checks for `claude-quota` on `PATH`, then runs **`ccusage --json`** through `/bin/zsh` when `ccusage` is installed. If that JSON shape differs from the fields below, use a small wrapper script or a custom provider command.

No absolute `/Users/...` path is hardcoded.

## JSON provider shape

Providers can emit JSON like:

```json
{
  "sessionPercent": 46,
  "weeklyPercent": 78,
  "sessionResetAt": "2026-05-12T12:07:00+02:00",
  "weeklyResetAt": "2026-05-15T19:44:00+02:00"
}
```

Claude-style JSON can use `currentPercent` and `currentResetAt` instead:

```json
{
  "currentPercent": 50,
  "weeklyPercent": 11,
  "currentResetAt": "2026-05-12T12:07:00+02:00",
  "weeklyResetAt": "2026-05-15T19:44:00+02:00"
}
```
