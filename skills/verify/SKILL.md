---
name: verify
description: Verify local changes (safety, hygiene, correctness) without looping
---

Run proportionate local verification (without looping) and apply this to what the user asked for:

- Inspect `git status --short`, `git diff`, `git diff --check` (read-only). Confirm `HANDOFF.md`, local research folders, `.env*`, and cookie/credential exports are ignored when relevant.
- Confirm no secrets, tokens, webhook URLs, usernames, or passwords appear in diffs or summaries.
- Re-read changed files; run the smallest relevant local checks/tests when available. Report what ran vs. unverified. Electron apps: `node scripts/check/typecheck.mjs`, `node scripts/check/lint.mjs`, `node scripts/build/all.mjs --no-package`, plus the local CDP lane where relevant — and a Windows-only green is half the gate (real-Linux VM run + CI macOS leg per `portal/_docs/electron/repo-and-verification.md` §19).
- Report concise findings only. Do not edit.
