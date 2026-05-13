---
name: flag-blocker
description: Use when something blocks progress and Mike needs to unblock it. Writes a high-visibility entry that OMI will surface in HEARTBEAT.md.
---

# Skill: Flag a blocker

When you hit something that requires Mike's input, credentials, decision, or hardware/keyboard:

```bash
./.omi/scripts/omi-log "Blocked on <thing>" \
  --status blocked \
  --task "<what you were trying to do>" \
  --blocker "<specific blocker>" \
  --next "Mike needs to <specific action>"
```

OMI's ingest hook sees `status: blocked` entries and:
1. Appends them to `HEARTBEAT.md` watch list at startup
2. Stores the blocker text in Brain DB as `type: constraint`
3. Surfaces it in the next session's startup summary

## Examples

```bash
./.omi/scripts/omi-log "Blocked on Apple Developer login" \
  --status blocked \
  --task "Submit Build 4 to TestFlight" \
  --blocker "ASC requires Mike to approve TestFlight build via 2FA on his phone" \
  --next "Mike: approve the 2FA prompt next time you check phone, then re-run xcodebuild -exportArchive"
```

```bash
./.omi/scripts/omi-log "Blocked on credentials" \
  --status blocked \
  --task "Wire up Stripe webhook" \
  --blocker "STRIPE_WEBHOOK_SECRET not in this project's .env.local" \
  --next "Mike: copy webhook secret from Stripe dashboard to .env.local"
```

## What makes a good blocker entry

- **Specific cause** — name the missing thing, not just "blocked"
- **Specific action** — tell Mike exactly what to do, not "fix this"
- **Resumable** — say what command/file to run/edit after he unblocks

A blocked entry without a `next:` action is a half-entry. Don't leave Mike guessing.
