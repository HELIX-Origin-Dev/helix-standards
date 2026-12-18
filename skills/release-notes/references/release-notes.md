# Release Notes Reference (Auto-Rendered by `release.yml`)

> **Release notes are automatically rendered and published by each repository's `release.yml` workflow** (canonical templates in `helix-test-lab/templates/release/<type>/release.yml`). `CHANGELOG.md` is the single source of truth — never hand-author separate release-notes files or manual `## ✨ Highlights` blocks.

## 1. `CHANGELOG.md` Input Contract

Every release reads its tagged section (`## [x.y.z] - YYYY-MM-DD`) directly from `CHANGELOG.md`:

```markdown
## [0.3.0] - 2026-12-18

Optional short opening summary paragraph (up to 3 lines) lifted into the
release blockquote and hub announcement.

### Added
- **Feature** — concise user-facing summary.

### Changed
- **Update** — what changed and why.

### Fixed
- **Bug** — what was fixed.
```

Supported subsection headings (mapped automatically to emoji headings by `release.yml`):
- `### Added` → `### 🆕 Added`
- `### Changed` → `### 🧭 Changed`
- `### Fixed` → `### 🛠 Fixed`
- `### Security` → `### 🔐 Security`
- `### Deprecated` → `### ⏳ Deprecated`
- `### Removed` → `### 🗑 Removed`
- `### Breaking changes` → `### ⚠️ Breaking changes`

## 2. Per-Release-Type Auto-Rendered Output Formats

All three repository release templates in `helix-test-lab/templates/release/<type>/release.yml` share the same core sections (no `## ✨ Highlights` block):

- `# 🎉 <Display Name> <tag>`
- `> <Opening summary paragraph from CHANGELOG.md, or fallback summary>`
- `## 📊 Release at a glance` (`Version`, `Released`, `Previous version`, `Bump`, `Reason`, `Comparison`)
- `## 🔎 What changed` (emoji-mapped `CHANGELOG.md` subsections with unwrapped lines)
- `## 🧭 Upgrade and action required`
- `## ✅ Verification`
- `## 🔗 Links` (`Comparison`, `Changelog`)
- `## 🙏 Thanks`

The Upgrade row, Verification `Platform assets` row, and bottom slot sections differ by release type:

| Release type | Template | Upgrade & Verification (`Platform assets`) | Bottom platform slots & backup scan |
|---|---|---|---|
| **`electron`** | `templates/release/electron/release.yml` | Upgrade points to per-platform slots below; Verification: `Platform assets \| see slots below \| Attached by the standalone packaging runners, each verifying its own build` | **3 headings, 6 preset arch slots:** `## 🪟 Windows builds` (`windows-x64`, `windows-arm64`), `## 🐧 Linux builds` (`linux-x64`, `linux-arm64`), `## 🍎 macOS builds` (`macos-x64`, `macos-arm64`); hourly `release-scan.yml` backfills missing legs |
| **`powershell`** | `templates/release/powershell/release.yml` | Upgrade points to the slot at the bottom; Verification: `Platform assets \| see slot below \| Attached by the packaging runner, verifying its own build` | **1 heading, 1 preset slot:** `## 🪟 Windows builds` (`windows-x64` filled with zip filename + `SHA256SUMS.txt` alongside PS 5.1/7+ suite check); hourly `release-scan.yml` backfills if missing |
| **`no-asset`** | `templates/release/no-asset/release.yml` | Upgrade: `Install <tag> \| See What changed below`; Verification: `Platform assets \| n/a \| No-asset release by design (see the repository)` | **No bottom slots** and **no `release-scan.yml`** (notes-only publish) |

### Slot Marker Layout (Asset Types)

Each preset block on `electron` and `powershell` opens with a pending marker and is replaced in place by the owning packaging job (or `release-scan.yml`) with attached filenames (or a manual source-build notice on zero-step capacity skips) without touching other slots:

```markdown
<!-- Electron example (6 slots across Windows / Linux / macOS) -->
## 🪟 Windows builds

<!-- slot:windows-x64 -->
**x64**: *`Pending package upload.`*
<!-- /slot:windows-x64 -->

<!-- slot:windows-arm64 -->
**arm64**: *`Pending package upload.`*
<!-- /slot:windows-arm64 -->

## 🐧 Linux builds

<!-- slot:linux-x64 -->
**x64**: *`Pending package upload.`*
<!-- /slot:linux-x64 -->

<!-- slot:linux-arm64 -->
**arm64**: *`Pending package upload.`*
<!-- /slot:linux-arm64 -->

## 🍎 macOS builds

<!-- slot:macos-x64 -->
**x64**: *`Pending package upload.`*
<!-- /slot:macos-x64 -->

<!-- slot:macos-arm64 -->
**arm64**: *`Pending package upload.`*
<!-- /slot:macos-arm64 -->
```

```markdown
<!-- PowerShell example (1 slot) -->
## 🪟 Windows builds

<!-- slot:windows-x64 -->
**x64**: *`Pending package upload.`*
<!-- /slot:windows-x64 -->
```

<!-- Keep CHANGELOG.md sections free of secrets, webhook URLs, local machine paths, or fabricated claims. -->
