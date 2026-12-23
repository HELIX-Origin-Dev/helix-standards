---
title: "Electron Standards — Repo Files & Verification"
description: "Electron standards: repo root files/gitignore standard and the verification standard."
slug: "electron/repo-and-verification"
category: "Electron Standards"
weight: 7
---
> **Legacy scope:** these pages mirror `skills/electron/SKILL.md` for remaining Electron apps. Current apps are Tauri v2 template apps — see [Tauri App Standards](/skills/tauri/). Shared coding topics live in the primary Coding standards ([Global Standards](/rules/global-standards/)).

## 18. Repo root files & gitignore standard

- Mandatory root set: `README.md`, `LICENSE`, `CHANGELOG.md` (Keep-a-Changelog
  + SemVer; `Unreleased` drained into dated sections at release), `SECURITY.md`, `CODE_OF_CONDUCT.md`, `.gitignore`, `VERSION`.
- Required `.github/hub.json` (aligned with `https://health.helix-origin.club/hub.schema.json`): per-repo hub & health-worker config — `$schema`, `exclude`, `display_name`, `abbreviation`, `category` (required), `fallback_description`, `featured` (flagship/spotlight), `docs_title`/`docs_url`, optional `host`/`path`, `platforms`, `topics` (discovery only; no `helix-cat-*`), and card image **source** paths in-repo (`icon`, `icon_light`, `preview_image`, `preview_image_light`). Both the hub build and the Cloudflare health worker (`/hub.json`) fetch it per repo (hub.json wins per field; `exclude` hides portal display only, never health monitoring), and the hub converts named image sources to card WebPs (256×256 icons, 1280×640 previews, dark+light).
- `.gitignore` uses the grouped box-drawing format (Dependencies / Build output / Caches / Secrets / Logs / Tests / Editors / Agent artifacts / OS / Scratch). `build/` itself is tracked — only `build/app/` and `build/installer/` (generated subtrees) are ignored, so icons and entitlements stay committed. Also ignored: `portal/_site/`, `portal/data/*.json`, `_logs/`, caches, `HANDOFF.md`/`AGENTS.md`/`research/` (local-only).
- README follows the org standard: theme-aware banner `<picture>`, shields badges, portal links, Installation + Development sections with commands that actually exist in `package.json`/`scripts/`.

## 19. Verification standard

A section is done when all of these are green (no in-repo test suite):

```bash
node scripts/check/typecheck.mjs        # both TS projects
node scripts/check/lint.mjs             # ESLint, warnings fail
node scripts/build/all.mjs --no-package # renderer + electron clean
node scripts/build/all.mjs --dry-run    # full nested plan, changes nothing
node scripts/dev/start.mjs              # dev loop boots
```

Packaging changes additionally require a full `npm run package` **on the target OS** (each OS layout verified on its own host; CI matrix covers all three when pushed). Every script entry point must honour `--dry-run` without mutating.

- **CDP smoke grows with the app.** `scripts/check/cdp-smoke.mjs` (`npm run check:cdp`, local-only) boots the built app with an isolated data root and drives the renderer over CDP. Each landed page/service surface extends the scenario in the same chunk (service-bridge probes, page navigation, live-data rendering where the lane has network) — a page that exists but is never walked by the smoke is unverified. Before a release, also run it against the **packaged exe** (`--exe=`) so asar/fuse packaging is covered. The smoke logs launch→heading ms (§13 startup budget).
- **Tests and check scripts live in the project or the lab — never in a developer's scratch folder.** Any test/lane a project actually needs (`typecheck`, `lint`, CDP smoke, parser fixtures, release probes) is committed inside that project's repo (`scripts/check/…`) or in `helix-test-lab` (`tests/{node,electron,powershell}/` and `tests/shared/`). A fresh clone must be able to reproduce every verification claim from committed files alone: local-only scratch scripts may gather one-off evidence, but no gate, doc, or handoff may depend on them. (The CDP smoke is in-repo per app for exactly this reason; it needs a display and a prior build, both documented in its header.)
- **Real-Linux verification via xplat-lab.** Hosted runners are containers on shared kernels — sufficient for typecheck/lint, not ground truth for packaging or filesystem semantics. Where a lane needs a real kernel/ext4 (Linux `.deb`/AppImage builds, filename edge cases), run it in an **xplat-lab** VM (public org repo; fetchable checksum-verified Ubuntu/Debian images, QEMU by default, `node scripts/vm.mjs start|wait|run|stop` from any clone). Keep guests on-demand (boot → verify → stop); never commit images or instance state.
- **Scraper fixture lane.** Apps that parse third-party HTML keep gzipped captures of the live pages under `scripts/check/fixtures/` plus a manual lane (`scripts/check/parser-fixtures.mjs`) asserting the extracted shapes the app depends on. Recapture when the lane fails against a redesigned page — the failure is the point: markup drift must surface in the lane, not in the app. Not part of CI profiles (needs no network at run time; captures are committed).

## 20. Applying this to lz-launcher and r34v-player

Start from this base as-is. Deviations are expected and allowed — they do not need permission from this document; they need a recorded reason in the project's own roadmap/handoff, and this guide should be updated whenever a deviation proves itself the better default.

**Tauri-era note:** LZ Launcher and NH Reader now ship as Tauri v2 template apps (see [Tauri App Standards](/skills/tauri/)), and R34V/R34G follow that path — these pages apply to Electron apps that have not migrated, and Electron-only mechanisms (hidden-browser engine, CDP lane, fixed grids, custom Electron packager/installer shell) must not be carried into Tauri rebuilds.

**Transfer wholesale:** repo layout (§2), platform layer (§4), IPC contract model (§3), LocalStore/settings/cache/logging patterns (§5, §9, §12), renderer shell/dock/pills/route-restore/overlay-window patterns (§6), design tokens + appearance (§7), i18n setup (§8), `scripts/` kernel and areas (§13), custom packager (§14), Setup shell + NSIS engine + launcher installer (§15), portal (§16), GitHub automation + org secrets (§17), root files/gitignore (§18), verification (§19).

**Replace per project:** domain services in `src/main/services/` (catalog client, auth, downloads → launcher product/download services or player media engine), shared domain modules in `src/shared/` (filter engine → launcher/r34v domain rules; cdn → asset mirrors), page set (keep shell + Settings/Library patterns; swap Reader for player/storefront surfaces), installer detection keys/names/icons, portal copy.

**Keep the invariants:** `process.platform` only in `platform/`; `VERSION` as source of truth; no hardcoded machine paths; secrets from org secrets/env only; user data deleted only via an explicit toggle; theme-aware images everywhere; no sibling-project references inside a repo.
