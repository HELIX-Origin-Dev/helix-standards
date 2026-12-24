---
title: "Release, Research & Verification"
description: "No Premature Version Bumps: During normal feature or bug-fix work, keep unreleased notes under [Unreleased] in CHANGELOG.md."
slug: "skills/release-and-verify"
category: "Skills Reference"
weight: 6
---

## Release Preparation (`release` & `release-notes`)

- **No Premature Version Bumps:** During normal feature or bug-fix work, keep unreleased notes under `## [Unreleased]` in `CHANGELOG.md`.

> [!WARNING]
> Do not create version tags, rename `[Unreleased]` to a version heading, or bump version files mid-development — version decisions happen **at release time**, using the SemVer rules below. The one mid-development exception is the **asset-driven bump**: anything shipping in release assets (including installer/packaging changes) warrants a bump declared in the same change, recorded under `[Unreleased]`; the tag/release itself is still cut only at release time.
- **Semantic Versioning (`major.minor.patch`):**
  - `MAJOR`: breaking changes after `1.0.0`
  - `MINOR`: backwards-compatible new features or architectural enhancements
  - `PATCH`: backwards-compatible bug fixes or visual/icon patches
- **Auto-Rendered Release Notes:** Release notes are **automatically rendered and published by each repository's `release.yml` workflow** directly from the tagged `CHANGELOG.md` section (`## [x.y.z] - YYYY-MM-DD`) into the single org template (no duplicated title heading; the opening blockquote is a real one-line summary derived from the changelog section; standard `### Added`/`Changed`/`Fixed`/`Security`/`Deprecated`/`Removed`/`Breaking changes` subsections map into the standardized emoji-headed sections (`📊 Release at a glance`, `🔎 What changed`, `🧭 Upgrade and action required`, `✅ Verification`, `🔗 Links`, `🙏 Thanks`) — no separate release-notes files or manual `Highlights` blocks (`skills/release-notes/references/release-notes.md` documents the `CHANGELOG.md` input contract and the single template):

| Release type | Verification (`Platform assets`) | Asset table & backup scan |
|---|---|---|
| **`tauri`** | `see table below` (lab Test Matrix build + per-platform attach jobs) | One conditional `## 📦 Assets` table (per-arch slots inside) + hourly `release-scan.yml` backfills missing arches |
| **`electron`** | `see table below` (per-platform packaging jobs) | One conditional `## 📦 Assets` table (per-arch slots inside) + hourly `release-scan.yml` |
| **`powershell`** | `see table below` (Windows zip + PS 5.1/7+ check) | One conditional `## 📦 Assets` table (`windows-x64` row) + hourly `release-scan.yml` |
| **`no-asset`** | `n/a` (notes-only release by design) | No asset table and no `release-scan.yml` |

```mermaid
flowchart LR
    Work["Feature / bug-fix work"] --> Notes["Accumulate notes<br/>under [Unreleased]"]
    Notes --> ReleaseTime{"Release time?"}
    ReleaseTime -->|not yet| Work
    ReleaseTime -->|yes| SemVer["Propose SemVer bump<br/>(Releases API gate)"]
    SemVer --> Changelog["Promote [Unreleased] in<br/>CHANGELOG.md (input contract)"]
    Changelog --> Verify["Verify hygiene<br/>(verify skill, below)"]
    Verify --> Publish["Push tag → release.yml<br/>auto-renders & publishes"]
```

## Verification (`verify`)

Runs proportionate, non-looping local hygiene verification on workspace changes:

- Inspects `git status --short`, `git diff`, and `git diff --check` read-only.
- Confirms `HANDOFF.md`, `research/`, `.env*`, and credential files are ignored and absent from staged changes.
- Re-reads modified files and runs only the relevant local test/check commands before reporting observed pass/fail results.
- Electron apps: typecheck + lint + build (`--no-package`) + local CDP lane; a Windows-only green is half the gate — real-Linux verification and the Windows + Linux CI gate complete it (macOS remains a source-build target).

## Pre-Edit Research (`research`)

Optional online verification skill for unfamiliar APIs, schemas, or OS security behaviors when requested. Stores structured notes in local research logs that stay gitignored and untracked (template at `skills/research/references/research-log.md`) so findings never leak into tracked project documentation.
