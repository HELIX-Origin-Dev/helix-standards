# Release Notes Reference (Auto-Rendered by `release.yml`)

> **Release notes are automatically rendered and published by each repository's `release.yml` workflow** (canonical single template in `helix-test-lab/templates/release/release-notes-template.md`). `CHANGELOG.md` is the single source of truth — never hand-author separate release-notes files or manual `## ✨ Highlights` blocks.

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

## 2. Auto-Rendered Output Format (single template for all types)

There is ONE release-notes template for every project type (`helix-test-lab/templates/release/release-notes-template.md` — the canonical spec). Every repository's `release.yml` renders the same core sections (no `## ✨ Highlights` block, no duplicated title heading — GitHub already displays the release title):

- `> <one-line summary derived from the CHANGELOG.md section: leading blockquote, else first bullet, else first prose line; sentence-truncated, never a placeholder pointer>`
- `## 📊 Release at a glance` (`Version`, `Released`, `Previous version`, `Bump`, `Reason`, `Comparison`)
- `## 🔎 What changed` (emoji-mapped `CHANGELOG.md` subsections with unwrapped lines)
- `## 🧭 Upgrade and action required`
- `## ✅ Verification`
- `## 🔗 Links` (`Comparison`, `Changelog`)
- `## 🙏 Thanks`
- `## 📦 Assets` — **conditional:** present only for types that ship assets; asset-free types omit it entirely. One single organized table (`Platform | Arch | Format | File`) with per-arch slot markers inside the table body; skipped/failed assets keep a manual-build row per missing format.

The Upgrade row, Verification `Platform assets` row, and asset-table rows differ by release type:

| Release type | Template | Upgrade & Verification (`Platform assets`) | Asset table & backup scan |
|---|---|---|---|
| **`tauri`** | `templates/release/tauri/release.yml` (live apps run the lab-mediated form: single lab Test Matrix call, one runner per platform, only missing arches built) | Upgrade points to the asset table below; Verification: `Platform assets \| see table below \| Attached via the lab Test Matrix build and per-platform attach jobs, each verifying its own assets` | **One `## 📦 Assets` table:** Windows/Linux/macOS per-arch rows + Android (`apk/aab`) + iOS (`ipa`) where shipped; hourly `release-scan.yml` backfills missing arches |
| **`electron`** | `templates/release/electron/release.yml` | Upgrade points to the asset table below; Verification: `Platform assets \| see table below \| Attached by the per-platform packaging jobs, each verifying its own build` | **One `## 📦 Assets` table:** Windows/Linux/macOS per-arch rows; hourly `release-scan.yml` backfills missing arches |
| **`powershell`** | `templates/release/powershell/release.yml` | Upgrade points to the asset table below; Verification: `Platform assets \| see table below \| Attached by the packaging runner, verifying its own build` | **One `## 📦 Assets` table** with the `windows-x64` zip row (+ `SHA256SUMS.txt` alongside PS 5.1/7+ suite check); hourly `release-scan.yml` backfills if missing |
| **`no-asset`** | `templates/release/no-asset/release.yml` | Upgrade: `Install <tag> \| See What changed below`; Verification: `Platform assets \| n/a \| No-asset release by design (see the repository)` | **No asset table** and **no `release-scan.yml`** (notes-only publish) |

### Slot Marker Layout (Asset Types)

The single asset table opens with a pending row per slot, replaced in place by the owning packaging job (or `release-scan.yml`) with attached filenames — or, for skipped/failed assets, one manual-build row per missing format — without touching other slots:

```markdown
## 📦 Assets

| Platform | Arch | Format | File |
|---|---|---|---|
<!-- slot:windows-x64 -->
| Windows | x64 | *Pending package upload.* | |
<!-- /slot:windows-x64 -->
<!-- slot:windows-arm64 -->
| Windows | arm64 | *Pending package upload.* | |
<!-- /slot:windows-arm64 -->
<!-- slot:linux-x64 -->
| Linux | x64 | *Pending package upload.* | |
<!-- /slot:linux-x64 -->
<!-- slot:linux-arm64 -->
| Linux | arm64 | *Pending package upload.* | |
<!-- /slot:linux-arm64 -->
<!-- slot:macos-x64 -->
| macOS | x64 | *Pending package upload.* | |
<!-- /slot:macos-x64 -->
<!-- slot:macos-arm64 -->
| macOS | arm64 | *Pending package upload.* | |
<!-- /slot:macos-arm64 -->
<!-- slot:android-apk -->
| Android | apk/aab | *Pending package upload.* | |
<!-- /slot:android-apk -->
```

<!-- Keep CHANGELOG.md sections free of secrets, webhook URLs, local machine paths, or fabricated claims. -->
