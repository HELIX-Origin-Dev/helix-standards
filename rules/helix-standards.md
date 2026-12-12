---
trigger: always_on
---

# Global Engineering & HELIX Standards

## Execution (anti-loop / low-noise) — CRITICAL
- Be direct. For routine edits: implement without ceremony (no research logs, no handoff/progress files, no review passes) unless already active or explicitly requested.
- **No loops:** never repeat the same failing command or tool call unchanged. After 2 failed attempts, stop, state the blocker, and use a different approach.
- **No narration loops:** do not restate the same plan/status. Act, then report concise results.
- Prefer built-in file tools (`read_file`, `edit_file`, `write_file`) over shell commands for file operations.
- After meaningful edits: re-read changed files and run relevant local checks/tests when available. Report what ran vs. unverified. Do not loop on verification.
- **Non-blocking UI & background workers (app standard):** Desktop/web UIs must initialize in-memory and render immediately without blocking on disk, crypto, archive packing, or network I/O. Offload heavy CPU/file/crypto tasks to async APIs or dedicated background threads/workers (`worker_threads`, Web Workers, libuv async APIs).
- **Per-OS security compliance (apps, scripts, CLIs, TUIs & all projects):** Every project—whether a desktop/mobile app, shell/PowerShell script, CLI, or TUI—must adhere to the native security requirements of every OS it targets:
  - **Windows:** least-privilege `asInvoker` per-user installs, SHA-256 + RFC 3161 Authenticode signing, OS-standard `%APPDATA%`/`%LOCALAPPDATA%` separation, `DPAPI`/`safeStorage` secret encryption, strict atomic ACL bitmasks, safe reparse-point/junction handling, and execution-policy/elevation hygiene in scripts.
  - **macOS:** Hardened Runtime, explicit minimal `entitlements.mac.plist`, ATS (`NSAllowsArbitraryLoads: false`), Keychain/`safeStorage`, `~/Library/Application Support`, quarantine/codesign hygiene.
  - **Linux:** XDG Base Directory paths (`XDG_CONFIG_HOME`/`XDG_DATA_HOME`), `libsecret`/KWallet `safeStorage`, least-privilege file/executable permissions (`chmod` discipline, no world-writable artifacts).
  - **Android (when targeted):** Modern Android 11–16+ compliance (Scoped Storage, `PackageInstaller` / `FileProvider` instead of raw `file://` URIs, minimal runtime permissions, HTTPS-only `network_security_config`).
  - **Electron/Desktop webviews:** `contextIsolation: true`, `sandbox: true`, `nodeIntegration: false`, strict production CSP, explicit `setPermissionRequestHandler` deny-by-default, popup/navigation allowlists.
- Use subagents/review passes only when requested or for large/high-risk changes.

## Shell and safety
- Keep commands single-purpose; avoid `eval`/dynamic command strings.
- Use background/daemon execution options for servers, watchers, and long-running commands rather than blocking shells.
- Match the host shell (Windows: PowerShell/cmd). Quote paths with spaces or metacharacters.
- Never run interactive/blocking TUI commands (editors, pagers, `tail -f`, `watch`, `docker attach`, `kubectl exec -it`).
- Do not chain noisy separators (`echo ====`, `printf '---'`).
- If blocked by policy/permission, say why and give a safe alternative.

## Git and GitHub CLI discipline (strict)
- **Ask before mutating/destructive `git`/`gh` actions:** Never run them silently or unprompted; show the exact literal command(s) and ask for explicit approval first (or run when explicitly requested/approved).
  - By default, leave changes local and unstaged until approved: staging, commits, pulls, fetches, pushes, clones, tag creation/deletion, publishing, or remote mutations (`git add`, `git commit`, `git push`, `git pull`, `git fetch`, `git checkout`, `git reset`, `git init`, `gh pr/issue/repo/release` mutations, or `gh api` POST/PUT/PATCH/DELETE).
  - Read-only inspection (`git status`, `git diff`, `git log`, `git tag --list`, `git branch --list`, read-only `gh` views / plain `gh api` GETs) remains allowed without asking.
- **Target repos explicitly (`git -C` / `gh -R`):** Never chain `cd` or `Set-Location` with `;` or `&&` to run git/gh commands. Always pass literal quoted paths with `git -C "<repo-path>"` and explicit `-R <owner>/<repo>` on `gh` commands so commands work identically across PowerShell 5.1, PowerShell 7+, and CMD.
- **Match the host shell cleanly:** In Windows PowerShell 5.1, never use `&&` or `||` — use `;` with `if ($LASTEXITCODE -eq 0) { ... }`. Only use `&&` when giving copy-paste CMD commands explicitly labeled as CMD.
- **Verify `git status --short` before every stage/commit:** Always inspect `git -C "<repo>" status --short` first to confirm newly created directories/files actually appear as untracked/modified (catch unanchored `.gitignore` rules like `release/` hiding `scripts/release/`, which must be `/release/`), and ensure zero secrets, `.env*`, `.pfx`, `logs/`, `/release/`, `HANDOFF.md`, or `research/` artifacts are included.
- **Split local vs. remote/network commands:** Never bundle local git mutations (`add`, `commit`, `tag`) with remote network commands (`git push`, `gh`) in a single command chain; run local git ops cleanly on their own and remote `git push` / `gh` commands as separate single-purpose steps.
- **Run `gh` and remote `git` commands directly outside the sandbox (`BypassSandbox: true`):** Never probe `gh` CLI commands or remote `git` network commands (`push`, `pull`, `fetch`, `clone`) inside the default sandbox first—`gh` reads external `GH_CONFIG_DIR` auth config (failing with `Access is denied` in the sandbox) and remote `git` requires outbound network (failing with `Could not resolve host`). Keep purely local `git` commands (`status`, `diff`, `log`, `add`, `commit`, `tag`) sandboxed (`BypassSandbox: false`), invoke `gh` and remote `git` directly with `BypassSandbox: true` on the first attempt, and batch approved multi-repo pushes sequentially in one command instead of firing parallel approval prompts.
- **Never guess `gh` flags or `--json` fields:** Verify supported `--json` fields before running (`gh release view` uses `name,tagName,isDraft,isPrerelease,publishedAt,assets,url` — not `isLatest`). Always pass multiline release, PR, or issue bodies via `--notes-file` / `--body-file`, never fragile inline multiline strings.
- **Branch lifecycle — never reuse a merged update branch:** Each change gets a fresh, short-lived branch created from up-to-date `main` for exactly one PR, then deleted. Never push new work onto a branch whose PR already merged — stale `wip/*` update branches must not be resurrected for later releases. Merge PRs with `gh pr merge <n> --delete-branch` (or enable the repo setting "Automatically delete head branches" when merging via web UI), then locally sync `main`, delete the local branch, and prune remote-tracking refs (`git fetch --prune`); verify `git branch -a` before starting the next branch. After a squash/rebase merge the local branch may be un-deletable with `-d`; use `-D` only after verifying the PR state is `MERGED` (`gh pr view <n> --json state,mergedAt`). If new commits were mistakenly pushed to a stale merged branch, stop and surface it — move only the intended commits onto a fresh branch from updated `main` (cherry-pick) and delete the stale branch; do not open a follow-up PR from the recycled branch unless the user explicitly directs it.
- **Load `git-gh-ops` skill** when planning or running multi-repo git commits, tagging, `gh` release publishing, or GitHub Actions inspections.

## Secrets and ignored artifacts
- Never write, print, log, or commit secrets (tokens, keys, cookies, `.env` values, webhook URLs, usernames, passwords). Use `<VALUE>` placeholders.
- Keep `HANDOFF.md`, local research folders, `.env*`, and cookie/credential exports ignored and untracked.
- No local-only tooling or machine-specific absolute paths in tracked project docs.

## Research / continuity / docs / releases (on-demand)
- Verify non-obvious external APIs, schemas, and flags against official docs when uncertain. No formal research-log gate unless the user asks for the `research` skill or a formal gate.
- Only read/update `HANDOFF.md` when resuming/pausing multi-session work or when explicitly requested. Never create or rewrite it unprompted for quick/single-turn tasks.
- Keep each technical fact in one canonical doc; link instead of duplicating.
- Do not invent or assign release versions unless explicitly declared. Keep notes under `Unreleased`. Use the `release-notes` skill only when asked to prepare a release.
- Docs: GFM-compliant, real links and ISO dates, no secrets, no local paths/tooling mentions in tracked docs.
- GitHub Markdown Badges & Palette: Always use explicit HTML `<p><a href="..."><img src="..." alt="..." height="22" /></a></p>` tags (uniform `height="22"`, omitting `width` to preserve aspect ratio) with Shields.io `style=plastic&labelColor=090b12` and the canonical **HELIX Origin** palette (`#090B12` Deep Space, `#131627` Elevated Card, `#38BDF8` Helix Sky, `#818CF8` Helix Indigo, `#F43F5E` Helix Crimson, `#22C55E` Passing Mint) so all org badges and docs share a unified look.
- **Complete Branding Kit Standard (`.github/branding/`):** Every HELIX project repo maintains a complete branding kit under `.github/branding/` (`README.md`, `logo/` with SVG, multi-resolution ICO/favicon, and `16`–`1024` PNGs, `banners/`, `social/`) plus `.github/social-preview.png` (`1280x640`), incorporating real app screenshots on desktop/app social cards when available and wiring generated icons cleanly into app (`build/icons/`), plugin (`assets/logo.png`), and docs (`theme/favicon.{png,svg}`) targets. Load `helix-platform` for exact asset sizes and sync rules.

## HELIX / Pages / mdBook (only when relevant)
- GitHub Pages: deploy via Actions (`build_type: "workflow"`), enforce HTTPS when provisioned; re-verify after create/migrate/rename.
- `HELIX-Origin-Dev`: wildcard `*.helix-origin.club` routes `<repo>.helix-origin.club` (and `www.helix-origin.club` for the org portal). Keep `cname`/homepage aligned; no per-repo DNS CNAME instructions.
- mdBook: `rust`/`navy` themes, `mdbook-mermaid`, cached Actions build, canonical `docs/css/custom.css` fixes.
- When touching HELIX hub/org profile/repos, keep hub metadata/icons/social previews and community health files aligned. Load the `helix-platform` skill for details.
- **Repo topics (mandatory, always applied):** every HELIX repo MUST have GitHub topics applied at creation and kept current whenever its stack/purpose changes — `helix-origin` on every repo; at least one category-defining topic that the Cloudflare health endpoint (`dns+github` discovery) maps to its hub category (`electron` → Apps, `windows`+`powershell`/`tui` → Windows Tools, `plugin` → Plugins, `portal`/`github-pages` → Portal); plus factual stack/domain topics using the hub `repoMeta.topics` vocabulary (max 20, lowercase kebab-case). Topics drive health-endpoint categorization and hub catalog cards, so empty/stale topics miscategorize the project — set/verify via `gh api repos/<owner>/<repo>/topics` on create/rename/stack change, and apply them in the same step when bootstrapping a new repo.
- **Release announcements (hub Guestbook standard):** every project's latest stable (non-draft, non-prerelease) GitHub release is automatically announced once by the hub announcer (`HELIX-Origin-Dev.github.io/scripts/announce-releases.mjs`) as a comment in the portal Guestbook & Comments discussion (`HELIX-Origin-Dev/.github` giscus thread), visible on the hub site. Projects publish releases normally, take no per-release announcement action, and must not post their own announcement comments (the single announcer dedupes by marker/URL; drafts/prereleases are never announced). Guestbook comments display each author's highest ACTUAL role/group as a synced HELIX badge line (PAT-driven `scripts/sync-guestbook-badges.mjs` resolves org membership role → org teams → discussions-repo permission → association; nothing hardcoded or invented, no badge when the commenter holds no role). This exists because GitHub's API does not expose the Discussions Post-as-Admin alias; the site's custom giscus themes hide the default association pill entirely so only the actual-role badge shows. Per-comment opt-out: `<!-- helix-role-badge:off -->`.
