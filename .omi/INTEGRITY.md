# INTEGRITY.md — What NEVER to put in `log.md`

`.omi/log.md` is committed to git. Treat every entry as **public to anyone with repo access**. Assume the log will be readable by:

- Future collaborators on the project
- Mike's iMac OMI ingest (which mirrors to Brain DB → text JSONL backup → public-ish git repo if OMI is ever pushed publicly)
- Any cloud service that scans repos (CI, dependency tools, security scanners)

Therefore **never log** any of the following:

## Hard prohibitions

| Category | Examples | If you logged one by accident |
|---|---|---|
| API keys / tokens | `sk-...`, `Bearer ...`, GitHub PATs, AWS keys, Stripe keys, Anthropic/OpenAI keys | Delete the value from the entry (replace with `<REDACTED>`), commit, **rotate the secret immediately** |
| OAuth tokens / refresh tokens | Google, GitHub, Auth0, Supabase service-role keys | Same: redact, commit, rotate |
| Passwords | DB passwords, SSH keys, master passwords | Same: redact, commit, rotate |
| Apple `.p8` key contents | StoreKit, APNs, App Store Connect API | Same: redact, commit, regenerate the key |
| User PII | Real names, emails, phone numbers, addresses of third parties | Redact and re-anonymize |
| Financial account specifics | Bank account numbers, routing numbers, specific balances, specific transactions | Redact |
| Legal-sensitive content | Active litigation details, attorney-client privileged content | Redact and consult Mike before re-logging anything related |

## Soft cautions (use judgment)

These are sometimes appropriate, sometimes not — think before logging:

- **App Store IDs, public URLs, repo names** — generally fine to log (already public)
- **Project IDs, workspace IDs, organization IDs** — fine if they're identifiers only; sensitive only if combined with auth
- **Stack traces** — fine, but redact any embedded paths that contain usernames or session tokens
- **Database schema** — fine; don't log production data samples
- **TODO comments referencing internal customer names** — replace with `<customer>` placeholders

## Good substitutes

| Don't log | Do log |
|---|---|
| `Used API key sk-ant-xyz123` | `Used the ANTHROPIC_API_KEY from ~/.zshrc; loader reads it via process.env.ANTHROPIC_API_KEY` |
| `Hardcoded password: hunter2 to test` | `Test setup uses dev DB credentials from .env.local — never committed` |
| `Customer Acme Corp's project ID is xyz` | `Demo customer project ID stored in DEMO_PROJECT_ID env var` |
| `Mike's bank account 1234-5678 has $XX,XXX` | `Mike's primary checking is at <bank>; balance details tracked outside repo` |

## Recovery procedure if a secret is logged

1. **Stop**. Don't push if you haven't already.
2. Open `.omi/log.md`, find the entry, replace the secret value with `<REDACTED — see git log for incident>`.
3. **Important:** redaction in the latest version isn't enough — the secret is in git history. After redacting:
   ```bash
   # If you haven't pushed yet:
   git rebase -i HEAD~N  # squash the bad commit out
   # OR
   git commit --amend  # if the bad commit is the most recent
   ```
4. If you've pushed: **rotate the secret immediately** (don't try to scrub git history on a shared repo unless Mike explicitly asks — it breaks every collaborator's clone).
5. Append a follow-up entry with `status: error` and a `decisions:` bullet documenting the rotation.

## Bottom line

When in doubt, don't log it verbatim. Log a *reference* to where the sensitive thing lives ("AWS key in 1Password vault 'mike-personal'") instead of the thing itself.
