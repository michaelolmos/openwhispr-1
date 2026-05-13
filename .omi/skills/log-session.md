---
name: log-session
description: Append a session-end entry to .omi/log.md. Required before ending any session in this project.
---

# Skill: Log this session

Use this at the end of every session in this project. Pick the level of detail that matches what happened.

## Minimal (you did basically nothing notable)

```bash
./.omi/scripts/omi-log "Brief exploration, no changes" --status note
```

## Standard (you shipped or made progress)

```bash
./.omi/scripts/omi-log "<one-line summary>" \
  --status shipped \
  --files "<comma-separated paths>" \
  --decision "<why you did it that way>"
```

## Rich (you learned something worth keeping in OMI's brain)

```bash
./.omi/scripts/omi-log "<one-line summary>" \
  --status shipped \
  --files "<paths>" \
  --decision "<reasoning>" \
  --learning "type=pattern text=<reusable rule>" \
  --learning "type=fact text=<concrete project detail>" \
  --learning "type=constraint text=<hard limit discovered>"
```

## Read-back

After logging:

```bash
./.omi/scripts/omi-status
```

Confirms your entry landed and shows any unlogged commits.

## When `omi-log` isn't available

If shell access is restricted, append the entry directly. See the template at the top of `.omi/log.md`. Use the HTML-comment markers exactly:

```
<!-- omi:entry -->
...
<!-- /omi:entry -->
```

## Cardinality

Log liberally. Multiple entries per session are fine. **A bad entry beats no entry.**
