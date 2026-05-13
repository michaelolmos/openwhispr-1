# OMI Project Agent — AI Session Contract

**You are working on a Mike project. This is non-negotiable: log what you did before ending.**

This file is the contract between you (any AI working on this project) and OMI (the persistent intelligence on Mike's iMac). It is read at session start by every Claude session and ingested by Cursor, Codex, GPT-5, and any other agent that respects `CLAUDE.md`.

---

## The rule

**Before you end a session — every session, no exceptions — call:**

```bash
./.omi/scripts/omi-log "<one-line summary>" \
  --task "<what you were asked to do>" \
  --status shipped|in-progress|blocked|error|note \
  --files "path1,path2" \
  --decision "<decision text>" \
  --learning "type=pattern|fact|constraint|preference text=<text>"
```

You can call `omi-log` multiple times in a session. Append liberally. **A half-formed log entry beats no entry.**

If you can't run a shell command (rare), append manually to `.omi/log.md` using the entry template at the top of that file.

## Why this is non-negotiable

Mike works across machines and models. He runs code in Cloud Dispatch, on his iMac, on his MacBook Air, and via raw API calls. **Anything you do in this session is invisible to OMI's persistent brain unless you log it here.** When Mike syncs the project back to his iMac, OMI reads `.omi/log.md` and ingests every entry into Brain DB, session memories, and curated memory. If you don't log, that knowledge dies with this session.

This is also how Mike audits what AIs have been doing in his projects. The log is the source of truth.

## When to log (not just session end)

Trigger an `omi-log` call at any of these moments:

1. **End of session** — always. Even if you did nothing notable, log a `status: note` entry saying so. Silence is ambiguous; an entry that says "nothing changed" is clear.
2. **After shipping** a feature, fix, or notable change — don't wait for session end.
3. **After making a non-obvious decision** — choice of library, schema change, architectural pivot.
4. **On hitting a blocker** — `status: blocked` with the specific reason in `blockers:`.
5. **On encountering a learning** — a non-obvious gotcha, a workaround, a behavior the codebase has that surprised you.

## What to log

Each entry should answer four questions:

| Question | Field |
|---|---|
| What did you do? | `task:` + `files:` |
| Why did you do it that way? | `decisions:` |
| What did you learn that's worth keeping? | `learnings:` (with `type:` set) |
| What's blocking you or what should Mike do next? | `blockers:` + `next:` |

The `learnings:` field is the highest-leverage one. **Type each learning correctly** — OMI routes them into different brain buckets based on type:

- `fact` — concrete project detail (URL, ID, path, version, config value)
- `pattern` — a reusable technique or "when X happens, do Y" rule
- `constraint` — a hard limit ("never do Z because W")
- `preference` — Mike's stated taste or working style
- `decision` — a choice Mike or you made and the reasoning
- `learning` — a mistake-avoidance lesson or gotcha
- `observation` — neutral note about codebase state
- `goal` — a stated objective for this project

## What NOT to log

Read `INTEGRITY.md` for the full list. Short version: **never log secrets, raw API keys, passwords, OAuth tokens, private user data, or specific dollar amounts of Mike's financial accounts.** If you accidentally log a secret, immediately delete the entry from `log.md`, force-commit the deletion, and rotate the secret.

## The entry format (if you're appending manually)

```markdown
<!-- omi:entry -->
id: <ISO-timestamp-and-short-hash>
date: <ISO 8601 with timezone>
host: <cloud-dispatch | imac | laptop | macbook-air | unknown>
machine: <hostname>
agent: <model-id or "manual">
branch: <git branch>
commit: <short SHA or "none">
task: <one-line>
status: <shipped|in-progress|blocked|error|note>
files:
  - <path>
decisions:
  - <bullet>
learnings:
  - type: <fact|pattern|constraint|preference|decision|learning|observation|goal>
    text: <text>
blockers:
  - <text or "none">
next:
  - <bullet>
<!-- /omi:entry -->
```

The HTML-comment markers are required — OMI's parser uses them to find entries. Don't change them.

## Tampering rules

- `.omi/log.md` is **append-only**. Never delete or modify existing entries. OMI's git pre-commit hook rejects commits that violate this.
- The only legitimate way to "remove" an entry is to append a correcting entry with `status: error` referencing the bad entry's `id:` in the `decisions:` field.
- If you find an entry that contains a secret, you may delete the secret value (replace with `<REDACTED>`) but keep the rest of the entry. Then commit and rotate.

## Verification

After logging, you can run:

```bash
./.omi/scripts/omi-status
```

It shows: last entry, how many commits have happened since the last log, and whether the git hooks are installed. If `omi-status` says "0 entries this session, 3 commits unlogged" — go back and log.

## Bottom line

**No log = no transfer to OMI = Mike loses the work.** Treat `omi-log` calls as part of the deliverable, not optional housekeeping.
