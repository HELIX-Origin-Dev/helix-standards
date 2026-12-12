# Changelog

All notable changes to **HELIX Standards** will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- **Agent integrations for all major agents + cross-platform standards TUI:** distribution templates under `templates/agents/` (universal `AGENTS.md`, Claude Code, Copilot, Cursor — Antigravity via existing installers) and a two-pane PowerShell TUI at `tools/Start-HelixStandardsTui.ps1` (`.cmd`/`.sh` launchers) browsing rules/skills/agents/templates/docs on Windows, Linux, and macOS, with headless `-List`/`-Category`/`-Search`/`-Version` and a CI smoke step on Ubuntu + Windows.
- **Modular test suites standard (mandatory for PowerShell repos):** thin `Run-Tests.ps1` runner (`-Filter` targeted runs, `-ListSuites`) over per-area `*.Tests.ps1` suites sharing `_harness.ps1`; monolithic test scripts are prohibited. Starter harness/runner in `templates/tests/`. Applied org-wide (Utility Manager 106, CFA 57, MKLink 59 assertions green on PS 5.1 + 7).
- **Repo automation suite standard (mandatory):** path-based PR labeling, label taxonomy sync, stale hygiene, triage auto-assign, Dependabot with patch/minor auto-merge, issue forms/PR template/CODEOWNERS, and CodeQL for JS/TS repos — canonical templates in `templates/automation/`. Privileged workflows use `${{ secrets.PAT_TOKEN || secrets.GITHUB_TOKEN }}`; plain `pull_request` trigger only (GitHub blocks `pull_request_target` by default in public repos since Dec 2026).
- **Actions/Node currency:** all org workflows bumped to latest `actions/*` majors (checkout v7, setup-node v7, cache v6, Pages actions v5/v6, artifact v7/v8) with `setup-node` pinned to Node 26 LTS, eliminating Node 20 deprecation notices.
- **Local agent artifacts are never tracked (mandatory gitignore):** `/.opencode/`, `AGENTS.md`, `HANDOFF.md`, `CLAUDE.md`, `/.cursor/`, `/.continue/` in every repo's `.gitignore`; untrack on sight (`git rm --cached`).
- **Root files & docs alignment (mandatory):** root set (`README.md`, MIT `LICENSE`, `CHANGELOG.md`, `SECURITY.md`, `CODE_OF_CONDUCT.md`, `.gitignore`) + mdBook/branding sets, with documented hub/profile exemptions; gaps backfilled org-wide.
- **Repo topics standard (mandatory, always applied):** every repo carries GitHub topics from creation — `helix-origin` everywhere plus category-defining topics the Cloudflare health endpoint maps to hub categories (Apps/Windows Tools/Plugins/Portal) and factual stack/domain topics; empty/stale topics miscategorize projects in health discovery and hub cards.
- **Discussion routing standard (hub):** comments go to the correct thread by construction — every project's latest stable release gets its own Announcements-category thread (title = release name, created once by the hub announcer `scripts/announce-releases.mjs`; title/marker/URL dedupe incl. legacy guestbook announcements; drafts/prereleases never announced; no per-project action required) and every project has a `<Project> — Q&A` thread in the Q&A category (idempotently seeded; exactly one per project, never delete/recreate). There is no catch-all guestbook surface on the portal anymore (legacy thread stays on GitHub, unfeatured); the portal renders threads from site-side generated `data/discussions.json`.
- **Discussion role badges (server-resolved header pills, actual roles):** each comment author's highest actual role/group (org membership → org teams → repo permission → association, resolved PAT-side by the hub discussion generator since the API hides the Post-as-Admin alias; nothing hardcoded/invented, no role = no pill) renders as a proper portal header pill from generated data — never a comment-body line (legacy badge lines are stripped). The hub Community Discussions section shows the **newest Announcement thread in a read-only panel** (Announcements are read-only for everyone except maintainers — never sidebar-selectable, never a comment target) and selects the active Q&A discussion from a **left sidebar** (main pane renders its comments); the comment box posts into the **selected Q&A** — Giscus is used solely as the GitHub login/posting transport (its timeline is hidden by the custom themes in `assets/css/giscus-*.css`; sidebar selection retargets it via giscus `setConfig`).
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
