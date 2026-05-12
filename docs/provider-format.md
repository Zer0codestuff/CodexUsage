# Provider Format

Codex Usage supports provider commands that print quota information to stdout.

## Primary supported text output

```text
Codex quota: session 46% (reset 05-12 12:07); weekly 78% (reset 05-15 19:44)
```

Parsed fields:

- `sessionPercent`: `46`
- `sessionReset`: `05-12 12:07`, resolved in the user's current calendar/timezone
- `weeklyPercent`: `78`
- `weeklyReset`: `05-15 19:44`, resolved in the user's current calendar/timezone

## Default provider

The app resolves the default provider from the current home directory:

```text
~/.hermes/scripts/codex-quota.py
```

No absolute `/Users/...` path is hardcoded.

## Future JSON provider shape

A future provider can emit JSON like:

```json
{
  "sessionPercent": 46,
  "weeklyPercent": 78,
  "sessionReset": "2026-05-12T12:07:00+02:00",
  "weeklyReset": "2026-05-15T19:44:00+02:00"
}
```
