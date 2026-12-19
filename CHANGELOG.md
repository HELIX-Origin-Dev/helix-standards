# Changelog

All notable changes to **HELIX Standards** will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.3.3] - 2026-12-18

### Added

- **Electron App Architecture Standards (`rules/helix-standards.md`):** codified Electron standards #1–#6 covering the Dual-Phase API Engine (`BrowserAPIEngine` hidden Chromium session + site-specific local filter/ID-slot engine), in-memory + persistent local disk caching, strict **4×8 (32 slots)** desktop / **1×8** single-column mobile grids with flush `object-fit: cover` viewports, background worker threads, native-first media/archive loading with offline priority, Library vs. Downloads separation with unified `+` collection dropdowns, local-first interactions with explicit Settings → Account Sync, and standardized app icons/AUMID/strict-packaging/dev DevTools.

## [0.3.2] - 2026-12-18

### Changed

- **Electron split installer docs:** updated `skills/electron/SKILL.md` §15 and `portal/_docs/electron/packaging-and-installer.md` for split installer resources (`embedded.zip` runtime cache, standalone `app.asar`, standalone `engine.exe`), Welcome-page engine-prep progress bar gating `Next`, and updated splash copy.
- **Cloudflare security baseline & health API discovery:** documented DNS reconciliation (`Zone:DNS:Edit`, strict hostname allowlist), hardened zone TLS/HSTS/WAF baseline, and health worker discovery URLs (`https://health.helix-origin.club/openapi.json`, `/mcp`, `/llms.txt`) in `rules/helix-standards.md`, `skills/helix-platform/SKILL.md`, and `portal/_docs/skills/helix-platform.md`.
- **Workflow & portal alignment:** synced release failure-issue/autofix workflow wiring (`.github/workflows/release.yml`) and portal table wrapping (`portal/_sass/content.scss`, `portal/scripts/build-pages.mjs`), plus updated `ROADMAP.md`.

### Fixed

- **Validator local-only hygiene:** `scripts/validate.mjs` now skips local-only/gitignored files during content/path checks and flags local-only paths only if tracked in Git (outside `templates/`).

## [0.3.1] - 2026-12-18

### Changed

- **Plugin & branding artwork refresh:** synced un-suffixed dark branding PNGs and updated `assets/logo.png` across the plugin bundle and portal docs.
- **Documentation & skill alignment:** updated `skills/electron/SKILL.md` (publisher Start Menu `HELIX Origin` folder standard), `skills/release-notes/`, and portal release/packaging docs to reflect workflow-rendered release notes across `electron`, `powershell`, and `no-asset` formats.

## [0.3.0] - 2026-12-18

### Changed

- **Combined release model (templates):** the canonical Electron release workflow is now publish-first notes-only with preset comment-marked slots, per-platform jobs that attach assets the moment their own builds finish (no cross-platform waiting), a report job for SHA256SUMS + notes sweep, and an hourly `release-scan.yml` backup for missing assets. Smart-queue gates/priority order retired. Arch-separated slot fills with per-format lines are mandatory for multi-package architectures.
- **Project naming scheme:** every project carries a full display name plus a shorthand abbreviation (initials of the entire name, initialisms carried intact, HELIX contributing only H); `hub.json` `abbreviation` is the hand-rolled definition of record. Identifiers (test banners, temp/log prefixes, window titles, title bars) use the abbreviation; images and formal titles keep the full name.
- **Config layout standard:** top-level `config\` with purpose-generic ini names (`app.ini`, `powershell.ini` launcher override, purpose subfolders) — never tool-named files; no legacy fallbacks.
- **Generic entry naming:** tools use `app.ps1` + `app.cmd` (this repo's TUI renamed from `Start-HelixStandardsTui.*`); launchers resolve portable PS7 → installed PS7 → Windows PowerShell 5.1.
- **TUI standards tightened:** inset-1 text padding on every element; list panes show actions only (short title + identifying current value) with explanations/full values in DETAILS & STATUS; title bars use project abbreviation + version + view.
- **Cleanup centralization:** the daily superseded-only run sweep is lab-owned; per-repo cleanup workflows/templates retired.
- **Hub exclusion for internal-only projects:** projects existing primarily for HELIX Origin's own use set `"exclude": true` in `hub.json` and are worded as the org's own infrastructure/standards; HELIX Standards itself is now excluded from the org hub catalog and framed as the org's own agent standards.

### Added

- **On-demand elevation standard:** probe-first, prompt only when an action needs it; strictly prompt-only (no services, no UAC policy changes). Mid-operation elevation in PowerShell TUIs runs as a separate minimized hidden elevated worker/broker (progress piped to the parent, result merged into the live session), with a resident broker started once via `[E]` as the preferred form.
- **Portal docs depth standard:** every per-project portal site must be detailed/extensive for both audiences with GFM mermaid diagrams and codeblocks where they aid comprehension.
- **Workflow sweep rule:** every project update must sweep all workflows (and embedded workflow commands in docs/scripts) for stale references in the same pass.
- Targeted branding generation (`--only`/`--variant`) in the portal branding tooling.

## [0.2.0] - 2026-12-17

### Changed

- **Release/packaging architecture standard:** Electron release workflows are notes-only (create release + preset comment-marked packaging slots); assets are built by ONE standalone packaging workflow per app whose per-platform matrix legs run the same daily-check/smart-queue/attach slot-fill standards (attach-only, runner-availability + genuine-failure issue gates, app priority LZ > NH > R34V > next for smart-queue gates). Marker-based slots (`<!-- slot:<name> -->`) are the standard for any post-publish notes update — fill-only, abort-untouched, no fallbacks; dedicated standalone workflows may be created per slot as needed. Canonical templates: `templates/release/release.yml` + `templates/release/packaging-build.yml`.
- **Test-suite boundary:** the helix-test-lab suite provides quality testing only (validation profiles, global suite, CodeQL via each repo's own workflow) and never consumes packaging runners or macOS runners — packaging pools are consumed solely by the apps' packaging workflows, which is what makes smart queuing effective against hosted-pool scarcity.
- **Electron standards imported as plugin skill:** the canonical Electron standard now ships with fresh clones as `skills/electron/SKILL.md` (rules/skills references resolve in-repo; published portal pages under `portal/_docs/electron/` mirror it for the docs site) instead of living only as a local org-root file with no clone source. Local-only files are never mentioned as sources in tracked content — pull from these tracked standards instead.
- **TUI standard generalized to all TUIs:** the three-pane design (framed title bar, aligned actions/details/console panes, framed hint bar, frame-once content-only updates, no auto-maximize, cursor discipline, glyph-trio capability selection) is now the org standard for every terminal UI, with per-stack adaptations — PowerShell canonical, Node/TypeScript requiring the most adaptation (render model, raw-mode input, capability detection, small-size breakpoints, snapshot tests), other stacks mapped onto their layout widgets.

## [0.1.0] - 2026-12-17

### Changed

- **Standards TUI three-pane rewrite:** the tools browser now uses the org three-pane design — framed title bar, aligned actions list beside a wrapped, colorized DETAILS & STATUS pane (file preview), a CONSOLE pane logging open/search/filter actions, and a framed hint bar. Frames draw once per view+size with content-only updates on navigation (no flicker), the terminal is never auto-maximized, and the cursor is hidden while the TUI is active. Shared frame primitives now live in `tools/frame.ps1` (copied from the HELIX App Manager frame, kept in sync per project); catalog building, headless `-List`/`-Category`/`-Search`/`-Version` modes, and cross-platform open behavior are unchanged.
- **Canonical glyph standard:** frame glyphs aligned to the windows-* Theme standard (UTF-8 rounded set, OEM block-element set, ASCII fallback; full field set, string-typed values).
- **Standards overhaul to shipped reality:** mdBook guidance replaced by the shared portal layout everywhere (`rules/`, `helix-platform` skill, portal `_docs`, README/ROADMAP); repo topics now require exactly one primary `helix-cat-*` topic (canonical set at `health.helix-origin.club/tags`) with `.github/hub.json` authoritative for the hub catalog; root-file standard gains `VERSION` as the app-version source and the portal site set; discussion routing rewritten to the shipped model (per-channel comments in the Releases/Docs/General purpose threads, unified announcer format with weekly Monday rewrite, gated `prune-discussions` keep-listing purpose threads plus one seeded intro post per community category (`seed-discussion-intros`), no giscus widget on the hub home); release flow documented as automatic/dispatch-model (tag → `ci.yml` dispatch → lab `electron-package`, x64 + arm64, version-free asset names) with asset-driven version bumps; Electron shell/installer standards (bottom-bar dock, minimal titlebar, modern-XP, single-instance, bundled pinned tools, org-wide LockedList/WinShell NSIS plugins, dry-run-only installer verification) added to the rules and agent-template highlights; harness-specific `BypassSandbox` wording replaced with environment-neutral network/auth guidance; validator documentation aligned to the portal checks it actually runs; fixed the unanchored `research/` gitignore rule that was hiding the `skills/research/` skill from git (now root-anchored `/research/`, skill tracked).
- Standardized the master logo border to the org-wide frame (rounded rect inset 40, radius 220, 28px gradient stroke @1024) via the new `scripts/assets/standardize-master-border.mjs`, and regenerated all branding icons (PNG size set and ICOs) via the new `scripts/assets/generate-icons.mjs`. Plugin `assets/logo.png` refreshed from the standardized master.
- Regenerated all social cards (GitHub, OpenGraph, X/Twitter) and platform banners as **brand-only assets** with no UI screenshots or version numbers, via per-repo `generate-social-preview.mjs`/`generate-banners.mjs` generators.

### Added

- **Standardized TUI test suite:** `tools/tests/` numbered suites (01 AST/PS 5.1 compatibility, 02 glyph standard, 03 catalog headless) with shared `_harness.ps1` and `Run-Tests.ps1` runner (46 checks).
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

### Fixed

- Shared frame denoiser: plugin-timings block exit now terminates at its footer line, so real output following the block is no longer swallowed.
- **Windows PowerShell 5.1 parsing:** UTF-8 BOMs added to the new frame/test scripts (without a BOM, 5.1 ANSI-decodes UTF-8 and byte `0x91` in block glyphs becomes a smart quote that breaks string parsing); all scripts parse clean under real 5.1.
