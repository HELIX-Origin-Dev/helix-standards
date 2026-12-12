---
name: git-gh-ops
description: Strict Git and GitHub CLI operational runbook for HELIX Origin repositories across PowerShell 5.1, PowerShell 7+, and CMD, covering repo targeting, pre-commit .gitignore hygiene, mutation approval, verified gh flags/--json fields, and release tag/publish flows.
---

# Git & GitHub CLI Operational Runbook (`git-gh-ops`)

Apply this runbook whenever running `git` or `gh` commands, especially across multiple HELIX Origin repositories, release tagging, or GitHub Actions / Releases workflows.

## 1. Cross-Shell Invocation Rules (Windows PowerShell 5.1 / 7+ / CMD)

- **Always target repositories explicitly:**
  - Use `git -C "<absolute-repo-path>" <subcommand>` — never rely on `cd` or `Set-Location` chained before `git`.
  - Use `gh <command> -R <owner>/<repo>` — never assume CWD matches the target GitHub repo.
- **Respect host shell syntax:**
  - **Windows PowerShell 5.1:** Do **not** use `&&` or `||`. Chain sequential steps with `;` and explicit exit checks:
    ```powershell
    git -C "<repo-path>" add -A; if ($LASTEXITCODE -eq 0) { git -C "<repo-path>" commit -m "feat: summary" }
    ```
  - **CMD instructions for the user:** Label explicitly as `CMD` when using `&&`.
- **Split local vs. remote/network execution:**
  - Never combine local git mutations (`add`, `commit`, `tag`) and remote network commands (`git push`, `gh ...`) in the same command call.
  - Keep local commands clean and atomic, and run remote `git push` or `gh` calls as separate single-purpose steps.
- **Sandbox boundary for `git` vs. `gh` (`BypassSandbox`):**
  - **Local `git` (`BypassSandbox: false`):** Run `status`, `diff`, `log`, `tag --list`, `add`, `commit`, and `tag` inside the sandbox.
  - **Remote `git` & all `gh` commands (`BypassSandbox: true` on first try):** Always run `git push/pull/fetch/clone` and all `gh` commands directly with `BypassSandbox: true` without probing the sandbox first (`gh` reads external `GH_CONFIG_DIR` auth config which fails with `Access is denied` inside the sandbox, and remote `git` cannot reach `github.com` without network).
  - **Multi-repo push batching:** Once approved for multiple repos, push them sequentially in a single unsandboxed command (checking `$LASTEXITCODE`) rather than firing N parallel approval prompts.
- **Pass multiline text via file:** Always pass multiline release notes, PR bodies, or issue bodies using `--notes-file "<path>"` or `--body-file "<path>"` rather than inline quoted newlines.

## 2. Pre-Commit & `.gitignore` Hygiene Checklist

Before staging or committing (`git add` / `git commit`):
1. Run read-only inspection first:
   ```powershell
   git -C "<repo>" status --short
   ```
2. **Verify expected new paths ARE visible:** If a newly created directory (e.g. `scripts/release/`) is missing from `git status --short`, check `.gitignore` for unanchored patterns like `release/` instead of `/release/` (and `logs/` vs `/logs/`). Fix the `.gitignore` pattern to root-anchor build outputs before running `git add`.
3. **Verify forbidden paths are NOT visible:** Confirm none of the following appear untracked/modified before staging:
   - `.env`, `.env.*` (except tracked `.env.example`), `*.pfx`, `*.p12`, `*.key`, `*.keystore`
   - `HANDOFF.md`, `research/`
   - `logs/`, `*.log`, `/release/`, `dist/`, `dist-electron/`
4. Never commit secrets, tokens, webhook URLs, passwords, or machine-specific local paths in tracked files.

## 3. Mutation Approval Protocol

| Category | Examples | Policy |
|---|---|---|
| **Read-only** | `git status`, `git diff`, `git log`, `git tag --list`, `git branch --list`, `gh run list`, `gh run view`, `gh release view`, `gh api` (GET) | Allowed without asking |
| **Mutating / Remote** | `git add`, `git commit`, `git push`, `git pull`, `git fetch`, `git checkout`, `git reset`, `git tag` (create/delete/move), `gh release edit/create/delete`, `gh pr/issue/repo` mutations, `gh api` POST/PUT/PATCH/DELETE | Show exact literal commands and ask explicit user approval first (unless already explicitly approved) |
| **Force / Rewrite** | `git tag -fa`, `git push -f` | Explicitly explain why moving the tag / force-pushing is needed and get approval before running |

## 4. Verified `gh` CLI Patterns & `--json` Field Reference

Do **not** guess `gh --json` field names. Run `gh <cmd> --json invalid` or consult these verified field sets:

- **`gh release view <tag> -R <owner>/<repo> --json ...`**
  - Valid fields: `apiUrl,assets,author,body,createdAt,databaseId,id,isDraft,isImmutable,isPrerelease,name,publishedAt,tagName,tarballUrl,targetCommitish,uploadUrl,url,zipballUrl`
  - **Note:** `isLatest` is NOT a valid JSON field on `gh release view` (use `gh release list -R <owner>/<repo> --limit 3` to inspect the Latest badge).
  - Recommended check command:
    ```powershell
    gh release view "vX.Y.Z" -R "<owner>/<repo>" --json name,tagName,isDraft,isPrerelease,publishedAt,assets,url
    ```
- **`gh run list -R <owner>/<repo> --workflow release.yml --limit 3`**
  - Inspect recent workflow runs after pushing `main` or a tag.
- **`gh run view <run-id> -R <owner>/<repo>`**
  - Verify all matrix jobs succeeded (or inspect `--log-failed` / `--job=<id>` if a job failed).

## 5. Release Tagging & Draft Publishing Runbook

1. Confirm `main` is committed, clean (`git status --short` empty), and pushed to `origin`.
2. Verify existing tags read-only: `git -C "<repo>" tag --list --sort=-version:refname`.
3. Request approval with exact commands to create and push annotated SemVer tag `vX.Y.Z`:
   ```powershell
   git -C "<repo>" tag -a vX.Y.Z -m "Release vX.Y.Z"
   git -C "<repo>" push origin vX.Y.Z
   ```
4. Monitor triggered workflow (`gh run list` / `gh run view`) until all OS/platform jobs finish and the draft release exists.
5. Verify draft release assets via `gh release view vX.Y.Z -R <owner>/<repo> --json name,tagName,isDraft,assets,url`.
6. Apply finalized notes (`--notes-file`) and publish:
   ```powershell
   gh release edit vX.Y.Z -R "<owner>/<repo>" --title "<Project> vX.Y.Z" --notes-file "<notes-path>" --draft=false --latest
   ```
7. Post-publish verification:
   ```powershell
   gh release view vX.Y.Z -R "<owner>/<repo>" --json name,tagName,isDraft,publishedAt,url
   ```
   Confirm `isDraft` is `false` and the public `url` resolves cleanly.

## 6. PR & Branch Lifecycle (no stale/reused update branches)

Update branches are single-use: one branch → one PR → deleted on merge. A merged branch is dead; never push new commits or later releases onto it (recycling a stale `wip/*` branch left behind by a merged PR is exactly the failure this prevents).

1. **Create fresh per change:** branch from an up-to-date `main` (`git fetch` first) with a descriptive name for that change only. Never reuse a branch name whose PR already merged.
2. **Merge with branch deletion (approval required — mutating):**
   ```powershell
   gh pr merge <n> -R "<owner>/<repo>" --delete-branch
   ```
   Web-UI alternative: keep the repo setting **Settings → General → Automatically delete head branches** enabled so merges clean up remotely.
3. **Clean up locally after merge:** switch to `main` and sync, delete the local branch, prune stale remote-tracking refs:
   ```powershell
   git -C "<repo>" checkout main
   git -C "<repo>" pull --ff-only
   git -C "<repo>" branch -d <branch>
   git -C "<repo>" fetch --prune
   git -C "<repo>" branch -a
   ```
4. **Squash/rebase-merge caveat:** after a squash or rebase merge, Git no longer sees the branch as merged, so `-d` refuses. Use `-D` only after verifying the PR actually merged:
   ```powershell
   gh pr view <n> -R "<owner>/<repo>" --json state,mergedAt,headRefName
   ```
   Proceed with `git branch -D <branch>` only when `state` is `MERGED`.
5. **Verify before next work:** `git branch -a` must show no stale head branch locally or under `remotes/origin/`. If a merged branch still exists remotely, delete it (`git push origin --delete <branch>`, approval required) instead of reusing it.
6. **Mistake recovery:** if new commits were already pushed to a stale merged branch, stop and surface it to the user. Move only the intended commits to a fresh branch from updated `main` (e.g. `git cherry-pick`), delete the stale branch, and open the PR from the fresh branch — do not open a follow-up PR from the recycled branch unless the user explicitly directs it.
