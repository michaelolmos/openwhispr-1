# AGENTS.md — Multi-Vendor Agent Contract

This file is read by AI coding agents that respect the `AGENTS.md` convention (Codex CLI, Aider, Cursor agents, GPT-5 codex mode, etc.).

The contract is the same as `CLAUDE.md` in this directory — **before ending any session, log what happened to `.omi/log.md`.**

The simplest way is the CLI:

```bash
./.omi/scripts/omi-log "<one-line summary>" --status shipped
```

Or for a richer entry:

```bash
./.omi/scripts/omi-log "Fixed X in Y" \
  --task "fix the redirect loop on /signup" \
  --status shipped \
  --files "src/auth/middleware.ts,src/routes/signup.tsx" \
  --decision "Removed AuthLayout wrapper on marketing routes per project pattern" \
  --learning "type=pattern text=AuthLayout on marketing routes causes login loops when Supabase is slow"
```

See `CLAUDE.md` for the full schema and rules. See `INTEGRITY.md` for what NOT to log.

## For non-Claude agents

If your tooling doesn't allow shell execution, append directly to `.omi/log.md` using the entry template at the top of that file. Use the HTML-comment markers exactly:

```
<!-- omi:entry -->
...fields...
<!-- /omi:entry -->
```

The markers are how OMI's parser finds your entry. Markdown rendering ignores them.

## Auto-fallback

Even if no AI ever logs anything, the `.git/hooks/pre-commit` hook auto-logs every commit. So as long as you `git commit` your work, at minimum OMI will see commit-level entries. The handcrafted entries via `omi-log` add the WHY and the learnings; commits give the WHAT for free.
