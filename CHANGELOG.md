# Changelog

All notable changes to **HELIX Standards** will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.3.1] - 2026-12-17

### Fixed

- **Windows PowerShell 5.1 parsing:** added UTF-8 BOMs to the new frame/test scripts. Without a BOM, 5.1 ANSI-decodes UTF-8 literals and byte `0x91` in block glyphs becomes a smart quote that breaks string parsing — the v1.3.0 CI/release legs failed on this. All scripts now parse clean under real 5.1.

## [1.3.0] - 2026-12-17

### Changed

- **Standards TUI three-pane rewrite:** the tools browser now uses the org three-pane design — framed title bar, aligned actions list beside a wrapped, colorized DETAILS & STATUS pane (file preview), a CONSOLE pane logging open/search/filter actions, and a framed hint bar. Frames draw once per view+size with content-only updates on navigation (no flicker), the terminal is never auto-maximized, and the cursor is hidden while the TUI is active. Shared frame primitives now live in `tools/frame.ps1` (copied from the HELIX App Manager frame, kept in sync per project); catalog building, headless `-List`/`-Category`/`-Search`/`-Version` modes, and cross-platform open behavior are unchanged.
- **Canonical glyph standard:** frame glyphs aligned to the windows-* Theme standard (UTF-8 rounded set, OEM block-element set, ASCII fallback; full field set, string-typed values).

### Added

- **Standardized TUI test suite:** `tools/tests/` numbered suites (01 AST/PS 5.1 compatibility, 02 glyph standard, 03 catalog headless) with shared `_harness.ps1` and `Run-Tests.ps1` runner (46 checks).

### Fixed

- Shared frame denoiser: plugin-timings block exit now terminates at its footer line, so real output following the block is no longer swallowed.

## [1.2.0] - 2026-12-17

### Changed

- **Standards overhaul to shipped reality:** mdBook guidance replaced by the shared portal layout everywhere (`rules/`, `helix-platform` skill, portal `_docs`, README/ROADMAP); repo topics now require exactly one primary `helix-cat-*` topic (canonical set at `health.helix-origin.club/tags`) with `.github/hub.json` authoritative for the hub catalog; root-file standard gains `VERSION` as the app-version source and the portal site set; discussion routing rewritten to the shipped model (per-channel comments in the Releases/Docs/General purpose threads, unified announcer format with weekly Monday rewrite, gated `prune-discussions` keep-listing purpose threads plus one seeded intro post per community category (`seed-discussion-intros`), no giscus widget on the hub home); release flow documented as automatic/dispatch-model (tag → `ci.yml` dispatch → lab `electron-package`, x64 + arm64, version-free asset names) with asset-driven version bumps; Electron shell/installer standards (bottom-bar dock, minimal titlebar, modern-XP, single-instance, bundled pinned tools, org-wide LockedList/WinShell NSIS plugins, dry-run-only installer verification) added to the rules and agent-template highlights; harness-specific `BypassSandbox` wording replaced with environment-neutral network/auth guidance; validator documentation aligned to the portal checks it actually runs; fixed the unanchored `research/` gitignore rule that was hiding the `skills/research/` skill from git (now root-anchored `/research/`, skill tracked).

### Added

- **Agent integrations for all major agents + cross-platform standards TUI:** distribution templates under `templates/agents/` (universal `AGENTS.md`, Claude Code, Copilot, Cursor — Antigravity via existing installers) and a two-pane PowerShell TUI at `tools/Start-HelixStandardsTui.ps1` (`.cmd`/`.sh` launchers) browsing rules/skills/agents/templates/docs on Windows, Linux, and macOS, with headless `-List`/`-Category`/`-Search`/`-Version` and a CI smoke step on Ubuntu + Windows.
- **Modular test suites standard (mandatory for PowerShell repos):** thin `Run-Tests.ps1` runner (`-Filter` targeted runs, `-ListSuites`) over per-area `*.Tests.ps1` suites sharing `_harness.ps1`; monolithic test scripts are prohibited. Starter harness/runner in `templates/tests/`. Applied org-wide (Utility Manager 106, CFA 57, MKLink 59 assertions green on PS 5.1 + 7).
- **Repo automation suite standard (mandatory):** path-based PR labeling, label taxonomy sync, stale hygiene, triage auto-assign, Dependabot with patch/minor auto-merge, issue forms/PR template/CODEOWNERS, and CodeQL for JS/TS repos — canonical templates in `templates/automation/`. Privileged workflows use `${{ secrets.PAT_TOKEN || secrets.GITHUB_TOKEN }}`; plain `pull_request` trigger only (GitHub blocks `pull_request_target` by default in public repos since Dec 2026).
- **Actions/Node currency:** all org workflows bumped to latest `actions/*` majors (checkout v7, setup-node v7, cache v6, Pages actions v5/v6, artifact v7/v8) with `setup-node` pinned to Node 26 LTS, eliminating Node 20 deprecation notices.
- **Local agent artifacts are never tracked (mandatory gitignore):** `/.opencode/`, `AGENTS.md`, `HANDOFF.md`, `CLAUDE.md`, `/.cursor/`, `/.continue/` in every repo's `.gitignore`; untrack on sight (`git rm --cached`).
- **Root files & docs alignment (mandatory):** root set (`README.md`, MIT `LICENSE`, `CHANGELOG.md`, `SECURITY.md`, `CODE_OF_CONDUCT.md`, `.gitignore`) + mdBook/branding sets, with documented hub/profile exemptions; gaps backfilled org-wide.
- **Repo topics standard (mandatory, always applied):** every repo carries GitHub topics from creation — `helix-origin` everywhere plus category-defining topics the Cloudflare health endpoint maps to hub categories (Apps/Windows Tools/Plugins/Portal) and factual stack/domain topics; empty/stale topics miscategorize projects in health discovery and hub cards.
- **Discussion routing standard (hub):** comments go to the correct thread by construction under a simple **Primary > Sub > Thread** model with no per-project categories — eligible updates add detailed-but-concise summary comments to three standing purpose threads in the Announcements GitHub category — Releases (stable releases: summary + highlights), Docs (docs pushes: full commit-message summary), General (manual eligible updates) — posted by the hub announcer `scripts/announce-releases.mjs` (scheduled + per-repo sender-workflow dispatch on release/docs events; marker/URL dedupe incl. legacy threads; drafts/prereleases never announced; no per-project action required beyond the sender workflow), Primaries are the Q&A and General GitHub categories, and Subs are topic subcategories (Help & Support, Troubleshooting, Feature Requests, General fallback) classified by the generator from thread titles (seeded threads never deleted/recreated). The portal renders threads from site-side generated `data/discussions.json`.
- **Discussion role badges (server-resolved header pills, actual roles):** each comment author's highest actual role/group (org membership → org teams → repo permission → association, resolved PAT-side by the hub discussion generator since the API hides the Post-as-Admin alias; nothing hardcoded/invented, no role = no pill) renders as a proper portal header pill from generated data — never a comment-body line (legacy badge lines are stripped). The hub Community Discussions section shows only the **newest announcement comment across the Releases/Docs/General purpose threads in a read-only panel** (Announcements category read-only for everyone except maintainers — never sidebar-selectable, never a comment target) and selects Primary (Q&A/General) > topic Sub from a **left sidebar**, lists that sub's threads in the main pane, and renders the picked thread's comments; each primary category pairs a seeded read-only explainer thread (shown atop the pane) with a dedicated discussion thread, and the compact, portal-themed comment box in the right column under the viewer posts into the dedicated discussion thread for the selected category (or the viewed user thread; Announcements is the only maintainer-only-creation category) — Giscus is used solely as the GitHub login/posting transport (its timeline is hidden by the custom themes in `assets/css/giscus-*.css`; thread selection retargets it via giscus `setConfig`).
- **PR & branch lifecycle rule (no stale/reused update branches):** fresh short-lived branch per change from up-to-date `main`, merged with `--delete-branch`, locally deleted and pruned after merge; merged `wip/*` branches must never be resurrected for later releases (documented in `rules/helix-standards.md` and the `git-gh-ops` skill, section 6).
- Standalone Antigravity plugin repository layout (`plugin.json`, `assets/`, `rules/`, `skills/`, `LICENSE`, `.gitignore`).
- Always-on global engineering, per-OS security, non-blocking UI/worker, complete `.github/branding/` kit, and Git/GitHub CLI rules (`rules/helix-standards.md`).
- Bundled operational skills: `git-gh-ops`, `helix-platform`, `release`, `release-notes`, `research`, and `verify`.
- Configurable cross-OS installers (`scripts/install.ps1`, `scripts/install.bat`, `scripts/install.sh`) supporting custom target/config directories, copy mode, and junction/symlink mode (`-Link` / `--link`).
- Manifest, skill frontmatter, and path-hygiene validator (`scripts/validate.mjs`) plus GitHub Actions CI & run-cleanup workflows.
- Canonical mdBook GitHub Pages documentation site (`book.toml`, `docs/`, `docs/health`, `theme/`, and `.github/workflows/pages.yml`) targeting `helix-standards.helix-origin.club`.
- Complete `.github/branding/` kit standard (rules, `helix-platform` skill, and mdBook docs) alongside 27 generated repo assets and community health files (`SECURITY.md`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `ROADMAP.md`).

## [1.1.1] - 2026-12-11

### Changed
- Standardized the master logo border to the org-wide frame (rounded rect inset 40, radius 220, 28px gradient stroke @1024) via the new `scripts/assets/standardize-master-border.mjs`, and regenerated all branding icons (PNG size set and ICOs) via the new `scripts/assets/generate-icons.mjs`. Plugin `assets/logo.png` refreshed from the standardized master.
- Regenerated all social cards (GitHub, OpenGraph, X/Twitter) and platform banners as **brand-only assets** with no UI screenshots or version numbers, via per-repo `generate-social-preview.mjs`/`generate-banners.mjs` generators.
