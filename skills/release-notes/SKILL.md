---
name: release-notes
description: Prepare semantic version proposals and professional release notes at actual release time
---

Use only when the user asks to plan, draft, or publish a release. Never assign versions to ordinary work — except the asset-driven rule: anything shipping in release assets (including installer/packaging changes) warrants a bump declared in the same change (workflow/CI/docs-only changes never bump asset repos; no-asset repos count all non-hidden changes), recorded under `Unreleased`; tags/releases are still cut only at release time.

## Workflow
1. **Confirm intent.** If no release declared, summarize eligible `Unreleased` items and stop (no version).
2. **Gather evidence.** Check published releases via `gh release list` / GitHub Releases API (never tag refs alone, which can exist without releases), plus `CHANGELOG.md` and the diff since the latest published release. Do not open or print secrets.
3. **Propose version.** Follow the Releases-API gate: never reuse an already-published version and never stack pre-release bumps over an unpublished history (`0.1.0` for a first release). Follow bump scope (asset repos count only files shipped in release assets; no-asset repos count all non-hidden changes). Breaking after `1.0.0` = MAJOR; compatible feature = MINOR; fix = PATCH (`0.y.z` breaking = MINOR, marked breaking).
4. **Ask approval.** Wait for explicit approval before editing the release section or bumping version files. Read-only `gh release list` / tag listing is allowed without asking; always ask for explicit approval before creating/deleting tags or running commit/push/publish mutations.
5. **Prepare `CHANGELOG.md` (not manual release notes).** GitHub release notes across all repo types (`electron`, `powershell`, and `no-asset` templates in `helix-test-lab/templates/release/<type>/release.yml`) are **automatically rendered and published by each repo's `release.yml` workflow** directly from the tagged `CHANGELOG.md` section (`## [x.y.z] - YYYY-MM-DD`). Do **not** maintain separate release-notes files or manual `## ✨ Highlights` blocks. Author a clear, accurate `CHANGELOG.md` section:
   - Optional short opening summary paragraph (automatically lifted into the release `> ...` blockquote and hub announcement).
   - Standard Keep-a-Changelog subsections (`### Added`, `### Changed`, `### Fixed`, `### Security`, `### Deprecated`, `### Removed`, `### Breaking changes`) — `release.yml` maps these to emoji headings (`🆕`, `🧭`, `🛠`, `🔐`, `⏳`, `🗑`, `⚠️`), unwraps indented continuation lines, and generates the shared core (`# 🎉`, `## 📊 Release at a glance`, `## 🔎 What changed`, `## 🧭 Upgrade and action required`, `## ✅ Verification`, `## 🔗 Links`, `## 🙏 Thanks`) in the format matching the repo's release type:
     - **`electron`**: Upgrade/Verification point to slots below; appends **6 preset arch slots** (`windows-x64`/`windows-arm64`, `linux-x64`/`linux-arm64`, `macos-x64`/`macos-arm64`), filled in place by parallel packaging jobs and hourly `release-scan.yml`.
     - **`powershell`**: Upgrade/Verification point to the Windows zip slot; appends **1 preset slot** (`windows-x64`), filled alongside PS 5.1/7+ verification and hourly `release-scan.yml`.
     - **`no-asset`**: Verification sets `Platform assets | n/a | No-asset release by design`; appends **no platform slots** and uses no `release-scan.yml`.
   - See `./references/release-notes.md` for the `CHANGELOG.md` input contract and the three auto-rendered output layouts.
6. **After approval:** move `## [Unreleased]` items into `## [x.y.z] - YYYY-MM-DD`, leave a fresh `## [Unreleased]`, mirror `VERSION` / `package.json` if bumping, and ask for explicit approval before running `git` commit/tag/push commands.
7. **Verify:** `CHANGELOG.md` heading/date and subsection names match the contract, links are real, and no secrets, local paths, or fabricated details appear.

Hard rules: no fabricated versions/dates/links/results; no secrets/webhook URLs/local paths in tracked notes; schema `version` != product release.
