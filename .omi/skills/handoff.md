---
name: handoff
description: Write a structured session-end handoff when Mike is going to resume this project later or hand it to another machine/agent. More detail than a normal log entry.
---

# Skill: Session handoff

Use this when:
- Mike is about to switch machines (e.g., Cloud Dispatch → iMac)
- You're finishing late and Mike will resume tomorrow
- You're handing off to another agent (e.g., Claude → Codex)
- A multi-session project just hit a natural checkpoint

The CLI:

```bash
./.omi/scripts/omi-handoff
```

This launches an interactive prompt that captures everything needed for a clean resume:

1. **Session summary** — what you did in 1-3 sentences
2. **Project state** — where the codebase is now (branch, last commit, build status)
3. **Open threads** — what's still in flight
4. **Resume command** — the literal command/action Mike or the next agent should run first
5. **Learnings** — what to add to OMI's brain
6. **Blockers** — what's preventing further progress, if anything

The output is a single, richer `omi:entry` with `status: in-progress` and an extra `handoff:` field containing the resume command.

## Manual version (no shell)

Append an entry to `.omi/log.md` matching the template, but with `status: in-progress` and add `next:` items that are *commands to run*, not just descriptions:

```yaml
next:
  - "cd ~/Documents/<project> && git checkout <branch>"
  - "Read SESSION-HANDOFF.md at the project root"
  - "Resume from Phase 3 in PLAN.md (Phase 1 + 2 shipped this session)"
```

## When NOT to use handoff

If the work was small or self-contained, just use `omi-log` with `status: shipped`. Handoff is for multi-session continuity — not every entry needs to be one.
