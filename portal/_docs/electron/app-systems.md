---
title: "Electron Standards — App Systems"
description: "Electron standards: i18n, state/security, domain core, archives, logging, and build tooling."
slug: "electron/app-systems"
category: "Electron Standards"
weight: 4
---
## 8. i18n

- Localisation infrastructure (`I18nProvider` + typed keys + a persisted
  locale setting) ships in **every** app, built on **Fluent**
  (`@fluent/bundle`, `.ftl` catalogues — chosen over hand-rolled plural/
  interpolation machinery for its CLDR plural support, text reordering,
  and bidi handling). New apps start on Fluent directly; the reader app's
  earlier hand-rolled module is converted to Fluent as its own section.
  The shipped locale set is scoped
  to what the site behind the app supports: if the site has no language
  switcher, the supported locale is simply the language it displays as
  (e.g. English-only ⇒ `en` only). The proven reader-app set is
  12 locales (`en` canonical, `ar`, `cs`, `el`, `he`, `ja`, `km`, `ro`,
  `tr`, `uk`, `zh-CN`, `zh-TW`); an English-only site ships English only,
  ready to extend when the site grows locales. Never inherit another
  app's locale set wholesale.
- Localisation ≠ translation: wording/register are per-locale; plurals use
  every `Intl.PluralRules` category the locale has, never English-shaped
  strings copied around.

## 9. State, persistence & security

- Settings/library persist through LocalStore with **serialized writes**
  (concurrent updates queue; last write wins intact) and per-key
  normalisation/fallbacks on load.
- Secrets (PIN, tokens) go through `safeStorage` (async APIs) — never
  plaintext JSON/config/logs.
- API cache is user-scoped where data is per-account (favourites/blacklist
  toggles invalidate correctly).
- Renderer hardening: `contextIsolation: true`, `sandbox: true`,
  `nodeIntegration: false`, strict CSP in `index.html`, deny-all permission
  handlers (`session.setPermissionRequestHandler` — the app-level API was
  removed in Electron 45 and crashes if called), navigation policy,
  `setWindowOpenHandler → deny`, AdShield-aware external opener.
- Boss key + PIN lock overlays are synced main↔renderer through contract
  events; the overlay covers content but the window itself is hidden/shown
  by the main-process shortcut service.
- Window geometry is clamped to the work area in DIP before first paint;
  fluid rem-based layout handles resolution/DPI diversity.

## 10. Domain core (shared, isomorphic)

- **Hard filtering is the defining feature.** Two levels: server-side query
  shaping (`buildSearchQuery` — language clause + capped `-tag:` exclusions
  + page bounds, de-duplicated against what the user typed) keeps results
  dense; client-side `filterGalleries` is authoritative and reports
  `hiddenByReason` tallies so the UI can explain short lists. Hard-hide is
  opt-out (`hardHideBlacklisted`); with it off, nothing is filtered.
- **Blacklist ≠ filter blocks.** The account blacklist is its own list:
  binary toggle in its own Settings section (local until explicit global
  sync). Effective blacklist = local list ∪ account ids (when sync on) −
  local exemptions. Filter blocks (`excludedTags`) never sync. Sync diff
  (`computeBlacklistSync`) pushes local additions and exemptions;
  unpulled account tags are never treated as locally removed. Union-merge
  favourites both ways without propagating removals.
- **CDN mirrors:** catalog returns relative paths; the app picks mirrors
  deterministically by gallery id (stable per gallery, walks pools on
  retry — `mirrorIndex`), with default pools when the API supplies none.
  Never hardcode mirror subdomains at call sites; always resolve through
  `cdn.ts`. User-Agent is `<app-name>/<version>`.
- **Deep links:** one shared parser for `nhentai.net` URLs and the custom
  scheme; look-alike hosts rejected. Registration is opt-in (Settings);
  delivery via second-instance argv, cold-start argv, macOS `open-url`,
  and pasted URLs in global search.

## 11. Offline library & archives

- Downloads are either a **folder of images** (with `metadata.json`
  sidecar) or a **CBZ** (streaming ZIP; writer runs in a worker). Both are
  first-class offline records playable via `nh-local://`.
- CBZ reading streams from the central directory — never extract-all.
- Non-ZIP archives (CBR/CB7) resolve through probe-ordered adapters:
  installed WinRAR/7-Zip/bsdtar (silent stderr, independent readers probed
  in order — a check that can quietly decline is a lie on some platform),
  with a bundled-tool floor. Symlink/reparse escapes and leftover partial
  profiles are guarded (`guards.ts`); profile deletion on Windows retries
  with `maxRetries` and verifies the directory is gone.
- Reading history records last page for resume-at-page labels.

## 12. Logging

- Main-process only, via `electron-log` wrapper (`appLogger.ts`).
- Separate dev/prod levels (`devLogLevel` / `prodLogLevel` settings keys);
  production defaults to silent (`null`). Settings Debug toggle applies to
  the running mode only. Logs land in the per-OS logs directory.

## 13. Build tooling (`scripts/`)

- `_common.mjs` kernel: scoped timestamped logging with phase banners,
  `--dry-run`/`HELIX_DRY_RUN=1` (orchestrators still spawn phase children
  with the flag forwarded — the one deliberate exception), timing, direct
  JS-bin resolution into `node_modules` (never `shell: true`, never spawn
  `cmd.exe`), `runPhaseScript` composition. **One script, one job**;
  composition happens by calling sibling scripts.
- Areas: `build/` (all → renderer → electron → package → installer, guarded
  order), `check/` (typecheck both projects; lint with `--max-warnings=0`),
  `dev/` (start = renderer + electron together; electron supports `--prod`,
  `--url`, `--restart` relaunch-on-change), `clean/dist.mjs` (generated
  output only), `release/` (per-OS thin launchers over `_runner.mjs`:
  typecheck → `all.mjs --target=<os>` with progress bar + timestamped log
  under `logs/`).
- `package.json` scripts are thin aliases only: `dev`, `build`
  (`all.mjs --no-package`), `start` (built app), `package` (full pipeline),
  `clean`.
- **Electron 45 removed the postinstall binary download.** After
  `npm ci`, run `npx install-electron` explicitly (CI does; local dev
  machines need it once). Newer npm also gates install scripts
  (`allowScripts`) — electron’s explicit command is unaffected.
- Vite config (`vite.config.mts`): root = `src/renderer`, `base: './'`
  (loads over `file://`), React plugin, `@`/`@shared` aliases, SCSS
  loadPaths for `_tokens`/`_mixins`, `outDir: dist` at repo root,
  Rolldown `manualChunks` as a **function** (vendor chunk for react).
- Tool resolution is env-first, then PATH, then env-derived standard
  locations — never machine-specific paths (see §1).

### Startup performance

Cold start is a designed budget, not an accident. Every Electron app:

- **Bundles main + preload** (`scripts/build/electron.mjs`, esbuild):
  one file each in `dist-electron/`, so first launch pays the
  module-graph cost once instead of hundreds of `require()`s inside
  the asar. Typechecking stays with `tsc`. Dependencies that resolve
  binaries/assets by package-relative path stay `external` and are
  asar-unpacked by the packager (§14).
- **Never builds the default application menu** —
  `Menu.setApplicationMenu(null)` at module scope (frameless apps
  draw their own chrome).
- **Keeps the startup path to window creation.** Directory creation
  is unawaited; service init (store/vault/cache/downloads/AdShield
  engine/…) hydrates in the background *after* the window exists,
  from in-memory defaults, with completion broadcast to the UI.
  Heavy engines (EasyList downloads, archive-tool downloads, FFmpeg
  probes) are deferred until after first paint — attach their
  cheap hook (e.g. session blocker) eagerly, load the engine lazily.
- **Measures launch → first heading** in the CDP smoke
  (`scripts/check/cdp-smoke.mjs` logs the ms figure every run) and
  treats regressions as defects. Installer first-launch extraction
  time (single-file exe → temp) is likewise observed at build
  verification, not discovered by users.
- V8 snapshot/startup-snapshot tricks are a **last resort**, only
  after bundling + deferred init are exhausted and the CDP metric
  still misses budget on a representative machine.

### Dependency management

- **Deprecation warnings are defects.** Root them out by changing
  dependencies: upgrade the direct package, replace it, force a
  fixed transitive version via `overrides`, or restructure the
  feature to drop the deprecated path. Changing multiple
  dependencies to satisfy this is expected and approved — a warning
  that survives a dependency change was not actually attempted.
  Verify with behavioral lanes (parser fixtures, packaged CDP),
  not just a clean install log.
- **Blocking is the documented last resort.** It is permitted only
  when removal is demonstrably impossible — e.g. the deprecated
  package is an unmaintained transitive leaf whose replacement
  breaks its consumer's verified API (attempt made, failure
  reproduced, evidence recorded). The repo then documents: the
  warning text, the blocked package + its parent chain, the fix
  that was attempted and how it failed, and the trigger that would
  reopen it (upstream release). No silent suppressions, no
  blanket `--ignore-scripts`/warning filters.
- **`npm audit` at 0** is the gate: use `overrides` for vulnerable
  transitive pins where the ecosystem tolerates it (behavioral
  checks decide), and say so in the commit/PR. Install-script
  approvals (`allowScripts`) are reviewed per package — known-benign
  build tooling may stay unapproved with the reason recorded;
  anything that executes code at install time gets scrutiny.
- Lockfile is committed; `npm ci` is the install path everywhere
  (CI included). `overrides` changes land with the lockfile update
  and a behavioral verification note.
