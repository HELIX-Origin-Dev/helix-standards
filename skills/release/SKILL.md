---
name: release
description: Prepare semantic release notes (no version bump until declared)
---

Load the `release-notes` skill and apply this to what the user asked for.

Use `CHANGELOG.md` `Unreleased` + relevant diffs and read-only tag listings. Do not assign a version until explicitly declared — except asset-driven bumps: anything shipping in release assets (including installer/packaging changes) warrants a bump declared in the same change, under `Unreleased`; tags are cut only at release time. Show bump rationale and ask for approval before editing release sections. Always ask for explicit user approval before creating/deleting tags, publishing releases, or running other mutating `git`/`gh` commands. No secrets, local paths, or fabricated details.
