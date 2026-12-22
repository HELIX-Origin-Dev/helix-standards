# Release templates moved to the test lab

Canonical release workflow templates now live in
**`helix-test-lab/templates/release/<type>/`** (electron, tauri,
powershell, no-asset), one set per project type so each format is
correct by construction:

- `electron/` — combined publish-first workflow + hourly
  release-scan (multi-platform packaging, per-arch slots).
- `tauri/` — Tauri v2 variant of the combined publish-first workflow +
  hourly release-scan: per-platform Tauri CLI bundle jobs (stock Tauri
  installers, version-free canonical asset names, per-arch slots).
- `powershell/` — publish-first + verify/package/attach + report,
  single windows slot, hourly scan attaching a missing zip.
- `no-asset/` — publish-only org-format notes (no assets, no scan).

The org release-notes format spec ships per type alongside the
workflows (`release-notes-template.md`); the release-failure issue
template remains `helix-test-lab/templates/release-failure-issue.md`.
