# HELIX Standards Roadmap

Tracking planned improvements for the **HELIX Standards** Antigravity plugin and distribution tooling.

## Implemented Baseline

- Standalone Antigravity plugin bundle (`plugin.json`, `rules/helix-standards.md`, and 8 skills: `electron`, `tauri`, `git-gh-ops`, `helix-platform`, `release`, `release-notes`, `research`, `verify`).
- Configurable cross-OS installers (`scripts/install.ps1`, `install.bat`, `install.sh`) supporting copy mode and safe junction/symlink mode (`-Link` / `--link`) with zero hardcoded paths.
- Local and CI validation (`scripts/validate.mjs`, `.github/workflows/ci.yml`), automated portal documentation (`helix-standards.helix-origin.club`), and full `.github/branding/` kit.

## Planned Milestones

- **Coding-standards-primary restructure (done for Electron, 2026-12-23):** the Coding standards section in `rules/helix-standards.md` is the PRIMARY, language-agnostic standard, now expanded extensively (purpose naming, naming collisions, modular structure, shared helpers, purity, honest stubs, state/startup, errors/logging, comments, scripts/tooling, dependency/toolchain discipline, verification discipline, consistency). `skills/electron` was rewritten from scratch as a thin Electron-only layer deferring all shared topics to it; the remaining skills (git-gh-ops, helix-platform, release, release-notes, research, verify) were swept and carry no restated coding topics. Remaining: reconcile Electron-era content with Tauri-template reality as the Tauri-based apps become the shipped baseline.
- **Additional Domain & Ops Skills:** Add dedicated quick-reference workflows for Cloudflare Worker subdomain/health endpoint management once standardized across the organization.
- **Extended Validator Checks:** Add YAML lint checks for workflow permissions/concurrency and automated link verification across `portal/_docs/` chapters.
- **Standards Alignment Completed Locally (2026-12-18):**
  - **Installer split extraction, Welcome prep progress & Electron runtime cache (Option 1):** updated `skills/electron/SKILL.md` §15 and `portal/_docs/electron/packaging-and-installer.md` (`embedded.zip` cached by Electron runtime stamp + standalone `app.asar` + background/on-demand `--extract-engine` for NSIS `engine.exe` with Welcome progress gating `Next`).
  - **Portal table row/column wrapping fix:** aligned the shared Obsidian portal stylesheet (`portal/_sass/content.scss`) and `portal/scripts/build-pages.mjs` (`.prose-table-wrap`).
  - **Release workflow failure-issue error posting & bounded autofix PR:** updated `.github/workflows/release.yml` to capture actual failed job/step error snippets and invoke bounded autofix PR attempts.

