---
title: "Electron Standards — Portal, Automation & Releases"
description: "Electron standards: portal docs sites, GitHub automation, notes-only releases, and standalone packaging runners (§17)."
slug: "electron/portal-and-automation"
category: "Electron Standards"
weight: 6
---
## 16. Portal & docs site

- Obsidian-theme portal: `portal/_config.yml` + `_docs/{user,developer}` +
  `_pages` + `_layouts`/`_sass`/`assets` + `portal/scripts/build-pages.mjs`
  (zero-install assembler; js-yaml/marked vendored; copies CNAME, config,
  assets, data into `_site/`). `mdBook` is retired org-wide.
- `portal/_site/` and `portal/data/*.json` are gitignored build output.
- Every branding image in any Markdown file is theme-aware (`<picture>`);
  portal banner markup survives the build verbatim.
- **Catalog categories mirror the health page.** The canonical
  category set lives at `health.helix-origin.club/tags` (categories,
  primary `helix-cat-*` topics, fallback patterns, per-repo
  assignment, heartbeat meta) — Portal, Windows Tools, Plugins,
  Node Tools, Apps. Agents/repos must consult `/tags` before
  assigning a repo topic or a `hub.json` category: every public repo
  carries exactly one primary `helix-cat-*` topic, and its
  `hub.json` `category` matches the mapped category. Keep the set
  small — with few projects, one bespoke category per project is
  noise. A repo with no primary topic falls back to health-page
  pattern matching and then Apps, which is how non-app tooling used
  to land mis-filed (helix-test-lab: `helix-cat-node`, not Apps).
- **Health endpoints:** `/tags` (above) and `/heartbeat` (last-run
  age/ok of the 5-minute health cron) are the machine-readable
  sources for categorization and liveness — prefer them over
  scraping the rendered health page.

## 17. GitHub automation & workflows

- Org automation suite per repo: labeler (`.github/labeler.yml`), label
  sync from `.github/labels.yml`, issue templates, PR template, `CODEOWNERS`,
  dependabot (npm + actions variants) with auto-merge for patch/minor,
  stale hygiene, triage auto-assign, CodeQL (build-mode none), announce-to-hub
  (purpose-thread dispatch); run cleanup is lab-owned (the helix-test-lab
  daily superseded-only sweep in `scripts/cleanup-runs.mjs`), not per-repo.
  Triggers use `pull_request`
  (not `pull_request_target`, which GitHub blocks in public repos), with
  fork-PR job guards.
- **Release workflow (org standard, publish-first):** tag-triggered
  (`v*`, plus `workflow_dispatch` with a `tag` input). The publish job
  creates the release (notes-only create, preset packaging slots) and
  builds/packages NOTHING, never searching CI artifacts. Then the same
  workflow's per-platform packaging jobs build on native runners
  (packagers refuse cross-packaging) — a check job emits legs only for
  missing assets, and attach that platform's assets AS SOON AS it finishes
  (parallel per-platform attaches — no platform waits on another platform's builds or attaches — `SHA256SUMS.txt`
  recomputed over all release assets, only its own slots filled); one
  report job opens ONE `[release]` issue per run for genuine leg
  failures. `release-scan.yml` (canonical copy:
  `helix-test-lab/templates/release/electron/release-scan.yml`) is the
  schedule-only hourly backup (at :17 UTC, no manual trigger): it checks
  the latest release, builds only missing assets, attaches them, and
  fills their slots. Windows signing from
  **org secrets** (`WINDOWS_CERTIFICATE`, `WINDOWS_CERTIFICATE_PASSWORD`,
  `WINDOWS_CODESIGN_CERT_THUMBPRINT` — visibility `ALL`) happens inside
  the Windows matrix legs, decoded to runner temp and deleted in an
  `always()` cleanup. Products: Windows signed Setup installer, Linux
  `.deb` + AppImage + tarball, macOS DMG — **in both x64 and arm64
  variants**: the Setup exe takes an `-arm64` suffix, all other asset
  names already carry the arch. **Release asset filenames carry no
  version number** (`LZ-Launcher-setup.exe`,
  `lz-launcher-linux-x64.tar.gz`, `lz-launcher-x86_64.AppImage`-style
  names without the version) — the version lives in the tag and
  release title; internal package metadata (deb control, AppStream,
  plist) still carries it.
- **Release publication is automatic, not draft:** the publish job renders
  the release body from the tagged `CHANGELOG.md` section (the changelog
  is the single source of truth and must be detailed and 100% accurate —
  no separately maintained notes files) into the org release-notes
  template (🎉 title, 📊 at-a-glance, ✨ highlights from the first Added
  bullets, 🔎 what-changed with emoji sub-headings 🆕/🧭/🛠/🔐/⏳/🗑/⚠️,
  🧭 upgrade table, ✅ verification, 🔗 links, 🙏 thanks), checksums with
  `find -type f` (multi-pattern uploads preserve directory structure —
  never `sha256sum *` — that checksum step belongs to the packaging
  attach job), and creates the release **published + Latest** with no
  attachments (`gh release create` without `--draft` and without asset
  arguments; main notes carry no asset-specific information beyond
  pre-appended packaging slots).
- **Publish-first packaging (pool-impairment isolation):** when a
  runner pool has failed-start/capacity trouble — currently hosted
  macOS (queue-and-cancel with zero steps; the Intel pool is scarcest) —
  packaging must not couple platforms to each other or to the release:
  the combined release workflow's per-platform jobs carry identical
  gates/logic adapted per leg (fail-fast off, attach-as-built per platform with a final report-job SHA/notes sweep, one genuine-failure report per run), so an
  impaired pool delays only its own slot; the schedule-only hourly
  `release-scan.yml` backup recovers whatever a cancelled run missed.
  Decoupling is the standing fix for any impaired pool until it fully
  recovers. Packaging builds use **no queue gates and no priority order** —
  platforms and apps build in parallel (no fixed stagger sleeps
  anywhere); if a scarce pool capacity-fails a leg, its slot is noted
  as a manual build and the next hourly scan retries it, so the daily
  backup (not staging) addresses pool scarcity. Manual republish goes through
  `release.yml` dispatch with an explicit tag; the scan binds to the
  latest release and skips present assets. This publish-first +
  daily-scan pattern (skip-if-present, attach-only backup,
  pre-appended slot-fill notes) is the org design for packaging
  runners generally.
- **Pages workflow:** push to `main` touching `portal/**` (or manual
  dispatch) → zero-build assemble → deploy. Note: force-pushes may not
  trigger path-filtered runs — dispatch manually when in doubt.
- **CI:** each Electron repo carries a thin `ci.yml` calling the lab's
  reusable `test-matrix.yml` (**quality lanes only** — the `electron`
   profile is validation-only: install → global suite → typecheck →
   lint, on Windows + Linux legs; the test suite never runs macOS legs
   and never packages — its retired `electron-package` profile is
   gone, and CodeQL runs via each repo's own `codeql.yml`). Push/PR triggers are
  path-scoped to the files those lanes read (app source, scripts,
  dependency + TS/Vite/ESLint config, the workflow itself, `hub.json`)
   so docs-only changes don't pay a multi-OS gate. Packaging proof
   belongs to the combined `release.yml` packaging jobs (daily
   `release-scan.yml` backup); local/VM
   packaging runs cover pre-release checks. There is
  deliberately **no per-repo test suite** (the retired `tests/` +
  vitest suites are not migrated); `scripts/` and workflows must never
  reference `tests/run.mjs` lanes. The org test lab (`helix-test-lab`)
   provides the reusable quality workflows (never macOS legs, never
   packaging) and is the **only** repo
  that may host a test suite — fully modular, parameterized per target
  repo, built up on demand. Boot/smoke verification is the per-repo
  CDP lane `scripts/check/cdp-smoke.mjs` (`npm run check:cdp`), local
  only (needs a display; isolated temp profile). **Electron binary
  caching:** release and lab-matrix workflows cache `@electron/get`'s
  download dir via `actions/cache` on `.electron-cache` (keyed by the
  target lockfile) and point `electron_config_cache` at it — the env
  var `electron/install.js` actually reads — so the ~110 MB binary
  downloads once per Electron version instead of on every run. Release
  workflows additionally cache the installed `node_modules` itself
  (exact lockfile key, **no restore-keys** — a partial restore could
  pair stale postinstall outputs with a newer manifest) and skip
  `npm ci`/`install-electron` on hits; the Electron zip cache remains
  the miss fallback. Evaluated and deliberately not cached: Chocolatey
  packages (nsis/osslsigncode — unpinned versions, temp-dir semantics,
  small downloads). Lab CI achieves the same via the Electron zip
  cache in the gate step (the gate's `npm ci` would wipe a restored
  `node_modules` anyway).
