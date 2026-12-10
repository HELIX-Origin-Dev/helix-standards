---
name: verify
description: Verify local changes (safety, hygiene, correctness) without looping
---

Run proportionate local verification (without looping) and apply this to what the user asked for:

- Inspect `git status --short`, `git diff`, `git diff --check` (read-only). Confirm `HANDOFF.md`, local research folders, `.env*`, and cookie/credential exports are ignored when relevant.
- Confirm no secrets, tokens, webhook URLs, usernames, or passwords appear in diffs or summaries.
- Re-read changed files; run the smallest relevant local checks/tests when available. Report what ran vs. unverified.
- Report concise findings only. Do not edit.
