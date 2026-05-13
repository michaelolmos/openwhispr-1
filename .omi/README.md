# `.omi/` — OMI Project Agent

This folder turns the project into a memory-aware system that talks to OMI on Mike's iMac.

## What it does

Whenever any AI works in this project — Claude (local, Cloud Dispatch, API), Codex, GPT-5, Cursor, Aider, or a human typing into a terminal — the agent logs what happened to `log.md`. When Mike opens this project on his iMac with OMI, OMI's SessionStart hook reads new entries, ingests the learnings into Brain DB, appends a synthesized block to `session-memories.md`, and updates curated memory if anything is high-value.

The result: **no work done in this project is ever lost to OMI**, no matter which machine or model it happened on.

## How it works (defense in depth)

| Layer | Mechanism | Fires when |
|---|---|---|
| 1 | `CLAUDE.md` + `AGENTS.md` instructions | Any AI reads these on session start and is told to call `omi-log` before ending |
| 2 | Git `pre-commit` hook | Every git commit auto-writes an entry to `log.md` (commit SHA, message, files) |
| 3 | Git `post-checkout` hook | Branch switches auto-write entries |
| 4 | `scripts/omi-log` + `omi-handoff` CLIs | Friction-free manual logging from anywhere |
| 5 | OMI SessionStart ingest | When Mike opens the project locally, OMI reads + ingests new entries |
| 6 | `omi-scan-all` cron (OMI side) | Daily walk of `~/Documents`/`~/Desktop` for `.omi/` directories — catches projects Mike hasn't opened recently |

If any one layer fails, the others still capture. Git hooks alone — which fire regardless of AI cooperation — are the foundation: every commit produces an entry.

## File layout

```
.omi/
├── README.md           ← this file (human-facing)
├── CLAUDE.md           ← Claude-specific session instructions (read on every session start)
├── AGENTS.md           ← multi-vendor agent instructions (Codex, Cursor, Aider, GPT-5)
├── INTEGRITY.md        ← rules: what NEVER to put in log.md (secrets, raw API keys, PII)
├── log.md              ← append-only session log (THE main artifact — committed to git)
├── ingested/           ← per-month archives of entries OMI has consumed
│   └── 2026-05.md
├── skills/             ← skill cards for AIs working in the project
│   ├── log-session.md
│   ├── flag-blocker.md
│   └── handoff.md
└── scripts/
    ├── omi-log         ← CLI: append a log entry
    ├── omi-handoff     ← CLI: write a structured session-end handoff
    ├── omi-status      ← CLI: show last entry + unlogged commit count
    ├── install-git-hooks.sh  ← installs pre-commit + post-checkout into .git/hooks
    └── hooks/
        ├── pre-commit       ← auto-logs every commit
        └── post-checkout    ← auto-logs branch switches
```

## Setup (one-time per project)

```bash
# From inside the project root:
.omi/scripts/install-git-hooks.sh
```

That installs the git hooks. The CLAUDE.md and AGENTS.md files are read automatically by AIs.

## For Mike

When you sync this project back to your iMac and open it with OMI, the SessionStart hook does the rest. You'll see a line at startup like:

```
[project-omi] Ingested 4 new entries from cloud-dispatch (claude-opus-4-7).
              7 learnings → Brain DB. 2 decisions → session-memories.md.
```

If you want to manually trigger an ingest from anywhere:
```bash
bun /Users/mo/Documents/KAI-clone/OMI-dev/.claude/Tools/project-omi/omi-ingest.ts <project-path>
```

## For the AI working in this project (you, reading this)

Read `CLAUDE.md` next. It tells you exactly when and how to log.

The one-line summary: **call `./.omi/scripts/omi-log "<summary>"` before the session ends, every time, no exceptions.** Failing to log = work lost when Mike syncs back.
