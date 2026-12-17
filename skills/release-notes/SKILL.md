---
name: release-notes
description: Prepare semantic version proposals and professional release notes at actual release time
---

Use only when the user asks to plan, draft, or publish a release. Never assign versions to ordinary work — except the asset-driven rule: anything shipping in release assets (including installer/packaging changes) warrants a bump declared in the same change (workflow/CI/docs-only changes never bump asset repos; no-asset repos count all non-hidden changes), recorded under `Unreleased`; tags/releases are still cut only at release time.

## Workflow
1. **Confirm intent.** If no release declared, summarize eligible `Unreleased` items and stop (no version).
2. **Gather evidence.** Read `CHANGELOG.md`, relevant diff/tags (`git tag --list --sort=-version:refname` read-only). Do not open/print secrets.
3. **Propose version.** Show previous/proposed/bump/rationale (SemVer). Breaking after 1.0.0 = MAJOR; compatible feature = MINOR; fix = PATCH. 0.y.z breaking = MINOR but mark breaking. First release is not assumed 1.0.0.
4. **Ask approval.** Wait for explicit approval before editing the release section. Read-only tag listing is allowed without asking; always ask for explicit approval before creating/deleting tags or running commit/push/publish mutations.
5. **Render notes.** Use the bundled template at `./references/release-notes.md`. Real values, ISO dates, omit empty categories. Required emoji headings:

| Section | Heading |
|---|---|
| Title | `# 🎉 <Project> <Version>` |
| Summary | `## 📊 Release at a glance` |
| Highlights | `## ✨ Highlights` |
| Changes | `## 🔎 What changed` |
| Added/Changed/Fixed/Security/Deprecated/Removed/Breaking | `### 🆕 Added` / `### 🧭 Changed` / `### 🛠 Fixed` / `### 🔐 Security` / `### ⏳ Deprecated` / `### 🗑 Removed` / `### ⚠️ Breaking changes` |
| Upgrade | `## 🧭 Upgrade and action required` |
| Verification | `## ✅ Verification` |
| Links | `## 🔗 Links` |
| Thanks | `## 🙏 Thanks` |

6. **After approval:** move `Unreleased` into a dated release section and leave a fresh `Unreleased`. Before running tagging/publishing `git`/`gh` commands, show the exact commands and ask for explicit user approval. For the Electron apps the tagged `CHANGELOG.md` section is the single source of truth — the release workflow renders the published (non-draft) release body from it via this template, so the changelog section must be detailed and 100% accurate; no separately maintained notes files.
7. **Verify:** emoji headings present, links real, no secrets/local paths/fabricated details.

Hard rules: no fabricated versions/dates/links/results; no secrets/webhook URLs/local paths in tracked notes; schema `version` != product release.
