---
title: "Engineering & Security Standards"
description: "rules/helix-standards.md is marked trigger: always on, so every rule listed here is active automatically across all workspaces when the HELIX Standards plugin is enabled."
slug: "rules/global-standards"
category: "Global Rules"
weight: 2
---

`rules/helix-standards.md` is marked `trigger: always_on`, so every rule listed here is active automatically across all workspaces when the **HELIX Standards** plugin is enabled.

## Execution Discipline (Anti-Loop / Low-Noise)

- Implement routine edits directly without ceremony (`HANDOFF.md` or formal research logs are only used when resuming multi-session work or explicitly requested).
- Never repeat the same failing command or tool call unchanged; after 2 failures, stop, report the blocker, and switch approaches.
- Prefer built-in file tools (`read_file`, `edit_file`, `write_file`) over shell commands for file edits.
- Re-read modified files and run relevant local checks/tests after meaningful edits, reporting clearly what ran vs. what remains unverified.

## Non-Blocking UI & Background Workers

Desktop and web UIs must initialize in-memory and render immediately without blocking the main/UI thread on disk, crypto, archive packing, or network I/O. Heavy CPU, filesystem, or cryptographic tasks must be offloaded to async APIs or background threads/workers (`worker_threads`, Web Workers, or libuv async APIs).

## Per-OS Security Compliance

Every HELIX Origin application, script, CLI, and TUI must enforce native OS security defaults:

| Target Platform | Baseline Requirements |
|---|---|
| **Windows** | `asInvoker` per-user installs, SHA-256 + RFC 3161 Authenticode signing, `%APPDATA%` vs `%LOCALAPPDATA%` separation, DPAPI / `safeStorage` encryption, atomic ACLs, safe reparse-point/junction handling, execution-policy hygiene |
| **macOS** | Hardened Runtime, minimal `entitlements.mac.plist`, ATS (`NSAllowsArbitraryLoads: false`), Keychain / `safeStorage`, `~/Library/Application Support`, quarantine & codesign hygiene |
| **Linux** | XDG Base Directory paths (`XDG_CONFIG_HOME` / `XDG_DATA_HOME`), `libsecret` / KWallet `safeStorage`, strict `chmod` permissions (no world-writable artifacts) |
| **Android** | Android 11–16+ compliance: Scoped Storage, `PackageInstaller` / `FileProvider` (no raw `file://` URIs), minimal runtime permissions, HTTPS-only `network_security_config` |
| **Electron WebViews** | `contextIsolation: true`, `sandbox: true`, `nodeIntegration: false`, strict CSP, deny-by-default `setPermissionRequestHandler`, popup & navigation allowlists |

## Git & GitHub CLI Discipline

- **Ask before mutating/destructive actions:** Never stage, commit, pull, fetch, push, tag, or mutate GitHub resources silently. Leave changes local and unstaged until approved (or explicitly requested).
- **Target explicitly:** Always use `git -C "<repo-path>"` and `gh <cmd> -R <owner>/<repo>` rather than chained `cd` / `Set-Location`.
- **Match host shell syntax:** Avoid `&&` and `||` in Windows PowerShell 5.1; use `;` with `$LASTEXITCODE` checks, and label CMD-only `&&` snippets explicitly.
- **Verify `.gitignore` before staging:** Run `git status --short` to ensure new tracked folders (e.g., `scripts/release/`) are visible and no `.env*`, `.pfx`, `logs/`, `/release/`, `HANDOFF.md`, or `research/` artifacts are included.
- **Separate local & remote calls:** Keep local mutations (`add`, `commit`, `tag`) separate from remote calls (`git push`, `gh`).
- **Verify `gh` flags:** Never guess `--json` field names; pass multiline notes/bodies via `--notes-file` / `--body-file`.
- **Branch lifecycle — never reuse a merged update branch:** Each change gets a fresh, short-lived branch from up-to-date `main` for exactly one PR, then deleted (`gh pr merge <n> --delete-branch`, plus local `main` sync, local branch delete, and `git fetch --prune`). Never push new work onto a stale `wip/*` branch whose PR already merged; after squash/rebase merges use `-D` only after verifying PR state `MERGED` via `gh pr view`. If commits land on a stale branch by mistake, surface it, cherry-pick them onto a fresh branch, and delete the stale branch. Repos whose protection allows direct `main` pushes may land verified, atomic commits directly on `main` instead — gates still run locally first; force-pushing `main` needs explicit approval.
- **Local agent artifacts are never tracked:** every repo's `.gitignore` must contain `/.opencode/`, `AGENTS.md`, `HANDOFF.md`, `CLAUDE.md`, `/.cursor/`, `/.continue/` (plus `.env*`/`*.log` hygiene). Untrack on sight (`git rm --cached`); the only exception is deliberate distribution templates (e.g. `templates/agents/` in helix-standards, negated there). `.gitignore`/`.gitattributes` use the HELIX grouped format (banner header + `# ── Section ──` purpose groups); every repo root carries `.gitattributes` with LF normalization (`* text=auto eol=lf`). Deliverable-grade binaries (executables, installers, archives, disk/VM images, media, fonts, PDFs) are never tracked as regular blobs — they are stored via Git LFS (patterns in `.gitattributes`) when they must live in the remote at all; small repo assets stay regular binary blobs.
- **Repo automation suite (mandatory):** path PR labeling, label-taxonomy sync, stale hygiene, triage auto-assign, Dependabot with patch-only auto-merge (only safe updates; anything above a patch is never auto-merged (PR open for manual review, linked tracking issue)), issue forms/PR template/CODEOWNERS, CodeQL for JS/TS repos. Privileged workflows use `${{ secrets.PAT_TOKEN || secrets.GITHUB_TOKEN }}` and the plain `pull_request` trigger — never `pull_request_target`, which GitHub blocks by default in public repos. Canonical templates: `templates/automation/` in this repo.
- **Modular test suites (mandatory for PowerShell repos):** thin `Run-Tests.ps1` runner with `-Filter` targeted runs over per-area `*.Tests.ps1` suites sharing `_harness.ps1` — never a monolithic test script. Suites must pass standalone and on both PowerShell 5.1 and 7+.
- **Root files & docs alignment (mandatory):** every project repo carries `README.md`, MIT `LICENSE`, `CHANGELOG.md`, `SECURITY.md`, `CODE_OF_CONDUCT.md`, `.gitignore`, and `VERSION` (the app-version source), plus the portal/branding sets. User docs follow one shared layout across projects — getting-started, a dedicated `user/tui.md` page for TUI projects (preview image in Layout, then Keybindings, then project sections), cli-reference, and project pages; only explicitly-needed per-project pages differ. The standard applies to page contents too: canonical section sequences per page type (getting-started: Requirements → Launch → First run → Configuration → Next steps; tui: Layout with preview image → Keybindings → project sections; cli-reference: Parameters → Examples → Exit codes; architecture; testing-and-ci), with canonical page names/titles (`testing-and-ci`, `Architecture`, `PowerShell 5.1 & 7+ Standards`). The hub and org-profile repos are explicitly excluded from the portal/docs set (no `portal/` — hub uses `status/`, profile uses `profile/README.md`). Projects that exist primarily for HELIX Origin's own internal use (e.g. HELIX Standards as the org's own agent standards, HELIX Test Lab as the org's own internal test infrastructure) set `"exclude": true` in `.github/hub.json` to stay out of the org hub catalog — catalog-only exclusion; the repo, docs site, and health categorization remain. Announcements are per-channel comments in the Releases/Docs/General purpose threads (`.github` Announcements category) via the hub announcer + weekly rewrite; each community category carries a seeded introduction post (prune-protected alongside the purpose threads by the gated `prune-discussions` workflow), and the hub home carries no giscus widget.
- **Modern-XP palette (Electron apps + installers, locked):** solid darker content ground; frames/buttons/bars in sunken bevels (no bubbled raised keys, no button drop shadows); flat-plastic gloss blend on hover/fills only; original installer bar renditions; 4px key/input radii, 12px panels; red close keys; Tahoma UI type with Trebuchet MS headings. Full values: `portal/_docs/electron/shell-and-styling.md` §§6–7. Partial coverage is a defect — the design only reads at 100%.

## Coding Standards (primary, all projects)

The Coding standards in `rules/helix-standards.md` are the primary, language-agnostic standard every other standard builds on — per-toolkit skills contain only their own mechanisms and defer here by reference, never restating shared topics:

- **Purpose naming:** every function, macro, variable, file, module, and token is named for what it does/holds (verbs for actions, nouns for state, predicates for booleans); purpose-grouping prefixes are fine, stutter/opaque coinages are banned, and the org name is never a code prefix.
- **Naming collisions:** check existing repos, roadmap/research (including planned-only projects), and GitHub before naming anything new; resolve collisions by renaming before scaffolding.
- **Modular structure & shared helpers:** one responsibility per file, thin composition roots, inward dependency direction, per-OS platform modules; extract by the third duplicated occurrence and keep one canonical definition per constant/token/route/channel.
- **Pure logic, honest stubs, state:** decision math as pure headlessly-testable functions; no dead placeholders (stubs reject/no-op honestly); in-memory authoritative state + on-device SQLite cache, background/chunked work, render-first startup budgets.
- **Errors, comments, scripts, dependencies:** never swallow errors or log secrets; comments explain why, not what; one script one job with dry-run and committed gates; deprecations are rooted out (suppression only as documented last resort), lockfiles committed, LTS-only CI runtimes, SHA-256-pinned build-time tools.
- **Verification:** run checks only when inputs changed, prove behavior through real usage paths, and keep every gate reproducible from committed files.

## Tauri Apps (current standard)

Current desktop/mobile apps are Tauri v2 template apps (LZ Launcher shipped; NH Reader is the reference template) — see [Tauri App Standards](/skills/tauri/) for the Tauri-specific mechanisms: native webview with stock UA (no CDP, no UA spoofing, no system-browser cookie extraction), `tauri.conf.json` + per-OS config merges, cfg-gated Rust platform modules, the bridge/command contract, least-privilege capabilities, the plugin baseline, the template SQLite worker store, and Taurifier-native builds with per-OS packaging. The Electron pages under Electron Standards are scoped to remaining legacy Electron apps.

## Canonical HELIX Origin Branding Tokens

| Token | Hex | Role |
|---|---|---|
| Deep Space | `#090B12` | Primary dark background & Shields.io badge `labelColor` |
| Elevated Card | `#131627` | Cards, panels, and dark documentation surfaces |
| Helix Sky | `#38BDF8` | Primary informational accent & license badges |
| Helix Indigo | `#818CF8` | Secondary accent & plugin badges |
| Helix Crimson | `#F43F5E` | Flagship accent & heading rule highlights |
| Passing Mint | `#22C55E` | Passing build / health status indicators |

GitHub README badges use uniform `height="22"` HTML `<img>` tags (`style=plastic&labelColor=090b12`) omitting `width` to preserve aspect ratio.

Every HELIX Origin repository also maintains a complete branding kit under `.github/branding/` (`README.md`, `logo/` with SVG, `.ico`/`favicon.ico`, and `16`–`1024` px PNGs, `banners/`, and `social/`) plus `.github/social-preview.png` (`1280x640`), wiring generated icons cleanly into app (`build/icons/`), plugin (`assets/logo.png`), and docs (`theme/favicon.{png,svg}`) targets. See [HELIX Platform & Org Sync](/skills/helix-platform/) for the exact asset layout.
