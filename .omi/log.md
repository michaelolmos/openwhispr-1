# OMI Project Log

**This file is append-only.** Every AI session in this project appends an entry below. OMI's iMac ingest reads entries past the last-ingested marker and routes them into Brain DB + session-memories.

Read `CLAUDE.md` in this directory for the contract. Read `INTEGRITY.md` for what NEVER to log.

---

## Entry template

When appending an entry by hand (no shell available), paste a block like this *below* the `## Entries` heading. The HTML-comment markers (`<!-- omi:entry -->` / `<!-- /omi:entry -->`) are what OMI's parser looks for — keep them exact.

```yaml
<!-- omi:entry -->
id: 2026-MM-DDTHH-MM-xxxxxx
date: 2026-MM-DDTHH:MM:SS-07:00
host: cloud-dispatch | imac | laptop | macbook-air | unknown
machine: <hostname>
agent: claude-opus-4-7 | claude-sonnet-4-6 | codex | gpt-5-codex | cursor | manual
branch: <git branch>
commit: <short SHA or "none">
task: <one-line summary>
status: shipped | in-progress | blocked | error | note
files:
  - <path>
decisions:
  - <bullet>
learnings:
  - type: fact | pattern | constraint | preference | decision | learning | observation | goal
    text: <text>
blockers:
  - <text or "none">
next:
  - <bullet>
<!-- /omi:entry -->
```

(That block is inside a Markdown code fence — the parser ignores fenced code blocks. Only entries appended **below** `## Entries` are processed.)

---

## Entries

<!-- New entries are appended below. Never delete or reorder existing entries. -->

<!-- omi:entry -->
id: BOOTSTRAP
date: 0000-00-00T00:00:00Z
host: omi-init
machine: omi-init
agent: omi-init
branch: none
commit: none
task: "Project log initialized"
status: note
files: []
decisions:
  - "Installed .omi/ project-agent scaffolding via omi-init"
learnings: []
blockers:
  - none
next:
  - "Install git hooks: ./.omi/scripts/install-git-hooks.sh"
<!-- /omi:entry -->
