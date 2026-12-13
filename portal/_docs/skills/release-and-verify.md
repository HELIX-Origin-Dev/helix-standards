---
title: "Release, Research & Verification"
description: "No Premature Version Bumps: During normal feature or bug-fix work, keep unreleased notes under [Unreleased] in CHANGELOG.md."
slug: "skills/release-and-verify"
category: "Skills Reference"
weight: 6
---

## Release Preparation (`release` & `release-notes`)

- **No Premature Version Bumps:** During normal feature or bug-fix work, keep unreleased notes under `## [Unreleased]` in `CHANGELOG.md`.
- **Semantic Versioning (`major.minor.patch`):**
  - `MAJOR`: breaking changes after `1.0.0`
  - `MINOR`: backwards-compatible new features or architectural enhancements
  - `PATCH`: backwards-compatible bug fixes or visual/icon patches
- **Structured Release Notes:** `skills/release-notes/references/release-notes.md` provides the standardized emoji-headed release template (`📊 Release at a glance`, `✨ Highlights`, `🔎 What changed`, `🧭 Upgrade and action required`, `✅ Verification`, `🔗 Links`, `🙏 Thanks`) enforcing strict secret and path hygiene.

## Verification (`verify`)

Runs proportionate, non-looping local hygiene verification on workspace changes:

- Inspects `git status --short`, `git diff`, and `git diff --check` read-only.
- Confirms `HANDOFF.md`, `research/`, `.env*`, and credential files are ignored and absent from staged changes.
- Re-reads modified files and runs only the relevant local test/check commands before reporting observed pass/fail results.

## Pre-Edit Research (`research`)

Optional online verification skill for unfamiliar APIs, schemas, or OS security behaviors when requested. Stores structured notes in local research logs that stay gitignored and untracked (template at `skills/research/references/research-log.md`) so findings never leak into tracked project documentation.
