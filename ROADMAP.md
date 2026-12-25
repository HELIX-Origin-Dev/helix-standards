# 🗺️ HELIX Standards — Project Roadmap

Standalone engineering standards plugin, domain skills, cross-OS installers, and validation tooling for AI coding workflows.

## 📊 Status At A Glance

| Area | Current State | Notes |
| --- | --- | --- |
| Plugin Bundle | ✅ Live | `plugin.json`, `rules/helix-standards.md`, and 8 domain skills |
| Coding Standards | ✅ Primary Core | Language-agnostic primary rules with thin toolkit skills |
| Cross-OS Installers | ✅ Live | `scripts/install.ps1`, `install.bat`, `install.sh` (copy or link mode) |
| Validation & CI | ✅ Live | `scripts/validate.mjs` and `.github/workflows/ci.yml` |
| Portal Docs & Branding | ✅ Live | `helix-standards.helix-origin.club` and `.github/branding/` kit |

## 🧱 Standards Architecture

```mermaid
flowchart LR
  Core["Primary Standards (rules/helix-standards.md)"] --> Skills["8 Domain Skills (electron, tauri, git-gh-ops, release, verify, etc.)"]
  Skills --> Inst["Cross-OS Installers (PS1 / BAT / SH)"]
  Inst --> Agents["AI Coding Tools (Antigravity, OpenCode, etc.)"]
  Core --> Val["Validator (scripts/validate.mjs)"]
  Val --> CI["CI & Portal Docs"]
```

## ✅ Current State

- **Standalone Plugin Bundle:**
  - Ships `plugin.json`, `rules/helix-standards.md`, and 8 skills (`electron`, `tauri`, `git-gh-ops`, `helix-platform`, `release`, `release-notes`, `research`, `verify`).
  - Organizes shared engineering rules once in `rules/helix-standards.md` so each skill stays concise and toolkit-specific.
- **Cross-OS Installers & Validation:**
  - Supports copy mode and safe junction/symlink mode (`-Link` / `--link`) across Windows, macOS, and Linux with zero hardcoded paths.
  - Validates plugin structure locally and in CI via `scripts/validate.mjs`.
- **Recent Standards Alignment:**
  - Restructured coding standards as the primary language-agnostic baseline (purpose naming, collision checks, modular boundaries, shared helpers, purity, honest stubs, non-blocking startup, errors/logging, dependency/warning discipline, and verification hygiene).
  - Updated installer documentation for split extraction and welcome prep progress, aligned portal table wrapping (`portal/_sass/content.scss`), and standardized failure-issue reporting and bounded autofix PR workflows.

## 🚀 Planned Milestones & Features

| Milestone | Status | Scope |
| --- | --- | --- |
| Unified Agent-Installation TUI | Planned | Grow `tools/app.ps1` into a single install/update/uninstall surface across AI tools |
| Tauri Baseline Reconciliation | Planned | Align legacy Electron-era wording with Tauri v2 template standards |
| Pre-Release & Roadmap Sync | Planned | Mirror hourly staggered `pre-release.yml`/`release.yml` and live Roadmap format rules |
| Cloudflare Ops Skill | Planned | Add quick-reference workflows for Worker subdomains and health endpoints |
| Extended Validator Checks | Planned | Add YAML lint checks for permissions/concurrency and portal link verification |

- **Tooling & Distribution:**
  - Expand `tools/app.ps1` with per-agent installed-state detection and install/update/uninstall actions backed by existing per-agent installers and `scripts/install.*`.
- **Documentation & Governance:**
  - Reconcile remaining Electron-era guidance with shipped Tauri v2 conventions.
  - Mirror current pre-release channel rules (`-alpha.N`, `-beta.N`, `-rc.N`), hourly staggered promotion workflows, and live Roadmap formatting rules into the published plugin ruleset.
  - Add automated YAML permission/concurrency linting and internal link checks across `portal/_docs/`.
