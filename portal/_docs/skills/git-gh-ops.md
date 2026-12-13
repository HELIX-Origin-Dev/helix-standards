---
title: "Git & GitHub CLI Operations (`git-gh-ops`)"
description: "The git-gh-ops skill provides a strict cross-shell operational runbook for git and GitHub CLI ( gh ) across Windows PowerShell 5.1, PowerShell 7+, and CMD."
slug: "skills/git-gh-ops"
category: "Skills Reference"
weight: 4
---

The `git-gh-ops` skill provides a strict cross-shell operational runbook for `git` and GitHub CLI (`gh`) across Windows PowerShell 5.1, PowerShell 7+, and CMD.

## Core Safeguards

1. **Explicit Target Paths & Repos**
   - Always pass `git -C "<repo-path>"` and `gh <cmd> -R <owner>/<repo>` instead of relying on shell working directory state.
2. **Host-Shell Syntax Safety**
   - Windows PowerShell 5.1 rejects `&&` and `||`; chain commands with `;` and explicit `if ($LASTEXITCODE -eq 0)` checks.
   - Local git operations (`add`, `commit`, `tag`) always run separately from network commands (`git push`, `gh`).
3. **`.gitignore` Hygiene Check**
   - Before staging, `git status --short` must show expected new directories (catching unanchored rules like `release/` instead of `/release/` that hide `scripts/release/`) and zero secrets, `.env*`, `.pfx`, `logs/`, `HANDOFF.md`, or `research/` files.
4. **Verified `gh` Flags & JSON Fields**
   - Never guess `--json` field names; `gh release view` supports `name,tagName,isDraft,isPrerelease,publishedAt,assets,url` (use `gh release list` to inspect the Latest badge).
   - Always supply multiline release notes, PR descriptions, or issue bodies using `--notes-file` or `--body-file`.
5. **PR & Branch Lifecycle (no stale branches)**
   - Update branches are single-use: fresh branch from up-to-date `main` → one PR → deleted on merge. Never reuse a merged `wip/*` branch for new work or later releases.
   - Merge with `gh pr merge <n> --delete-branch` (or the repo's "Automatically delete head branches" setting), then sync local `main`, delete the local branch, and `git fetch --prune`; verify with `git branch -a`.
   - After squash/rebase merges, `-d` may refuse; verify `MERGED` state via `gh pr view` before using `-D`.
6. **Automation Tokens & PR Triggers**
   - Privileged workflows (labeling, label sync, stale, auto-merge) pass `${{ secrets.PAT_TOKEN || secrets.GITHUB_TOKEN }}` — elevated org token with default-token fallback.
   - Use the plain `pull_request` trigger with a same-repo job guard; never `pull_request_target` (blocked by default in public repos since Dec 2026 → `startup_failure`).
   - Draft release notes come from the matching `CHANGELOG.md` section (PowerShell workflows extract it and fail if missing); enrich with the release-notes template at publish time via `--notes-file`.
7. **Direct Unsandboxed Remote & Auth Execution**
   - Run purely local `git` commands (`status`, `diff`, `log`, `add`, `commit`, `tag`) inside the sandbox.
   - Run `gh` CLI commands (which read external `GH_CONFIG_DIR` auth config) and remote `git` network commands (`push`, `pull`, `fetch`, `clone`) directly outside the sandbox (`BypassSandbox: true`) on the first attempt without probing the sandbox first, and batch approved multi-repo pushes sequentially in one command.

## Standard Release Tag & Publish Flow

```mermaid
flowchart TD
    Clean["1. Verify clean main + pushed commits"] --> Tags["2. Check existing tags (read-only)"]
    Tags --> Approve["3. Request user approval for tag + push"]
    Approve --> Watch["4. Monitor workflow run via gh run view"]
    Watch --> Assets["5. Inspect draft assets via gh release view"]
    Assets --> Publish["6. Apply --notes-file & publish (--draft=false --latest)"]
    Publish --> Verify["7. Confirm isDraft=false and live release URL"]
```
