---
title: "Electron Standards — Principles & Layout"
description: "Electron standards: principles, repository layout, and the bump-scope rule."
slug: "electron/principles-and-layout"
category: "Electron Standards"
weight: 1
---
> Org-root standards guide extracted from the **nh-reader 0.4.0** ground-up
> rebuild (`repos/nh-reader`). Use this as the **base** when rebuilding
> **lz-launcher** and **r34v-player**: start from the structure, shell,
> platform layer, IPC model, tooling, packaging, installer, portal, and
> automation described here; replace only the domain services/features.
> Every item below exists in the nh-reader tree at 0.4.0 and is the proven
> pattern.
>
> **This guide is a living baseline, not a lock-in.** Where a project needs
> something different, make the change deliberately, record why in that
> project's `HANDOFF.md`/`ROADMAP.md`, and update this guide when the
> pattern itself is superseded — the guide follows the code, never the
> other way around.

## 1. Principles

- **Self-contained repos.** A project repo never references, imports, or
  invokes a sibling project at runtime or build time. Org-root docs are the
  only place cross-references may appear.
- **Cross-OS from day one.** Windows, macOS, and Linux are designed and
  verified in every section, not bolted on at the end. Packaging happens on
  the target OS (no cross-packaging).
- **`VERSION` is the version source of truth** (root file, mirrored in
  `package.json`). Build, packager, and installer all derive from it.
- **Version bumps are asset-driven.** Any change to content that ships
  in release assets — app code, installer engine/shell, bundled tools,
  icons — warrants a `VERSION` bump (with a CHANGELOG entry) in the
  same change. Docs-, portal-, and CI-only changes do not. The bump
  lands with the change; tags/releases happen only at release time.
- **No hardcoded machine paths.** Tools resolve via env override → PATH →
  env-derived standard locations (`ProgramFiles`, `WINDIR`, …). No
  machine-specific absolute tool-path literals anywhere.
- **Secrets never in plaintext tracked files.** Credentials live in OS
  secure storage (`safeStorage`) or gitignored org env files; CI gets them
  from **org-level GitHub secrets** (visibility `ALL`), staged into runner
  temp only and deleted afterwards.
- **Modular scripts wrap native tools.** `scripts/` entry points are thin
  one-job wrappers over `tsc`/`vite`/`electron`/`eslint` — never replacements
  for them. `package.json` scripts are thin aliases with standard names.
- **Docs describe current state only.** No narration of discarded work
  (CHANGELOG is the historical exception). Per-project docs never reference
  sibling projects.
- **Deprecations are rooted out, not tolerated** (see §13 Dependency
  management). If a dependency (direct or transitive) emits a deprecation
  warning, the fix is to change dependencies — upgrade, replace, or
  override, even when that means changing several packages at once —
  until the warning is gone. Blocking the warning may remain only where
  removal is demonstrably impossible (upstream-blocked), with the
  evidence recorded in the repo (§13 states the bar).

## 2. Repository layout

```
src/
├── main/                  Electron main process
│   ├── index.ts           composition root: lifecycle, window(s), wiring
│   ├── platform/          per-OS adapters (only place process.platform appears)
│   │   ├── types.ts       adapter contract
│   │   ├── common.ts      shared adapter logic (directories, file names)
│   │   ├── windows.ts / macos.ts / linux.ts
│   │   └── index.ts       getPlatform() — create/cache the adapter
│   ├── services/          feature logic behind narrow interfaces
│   │   ├── store.ts           LocalStore: settings/library persistence + PIN
│   │   ├── nhentaiClient.ts   catalog API client (rate limit, CDN discovery)
│   │   ├── apiCache.ts        two-tier API cache
│   │   ├── authService.ts     account session + Cloudflare shield
│   │   ├── downloadService.ts queue, folder/CBZ downloads, offline records
│   │   ├── cbzReader.ts       streaming ZIP reader (central-directory only)
│   │   ├── cbzWriter.ts       CBZ writer (paired with worker below)
│   │   ├── adblocker.ts       request interception (@ghostery/adblocker-electron)
│   │   ├── appLogger.ts       electron-log wrapper, dev/prod levels
│   │   ├── appDirectories.ts  per-OS data/log/cache dirs via platform adapter
│   │   ├── localProtocol.ts   nh-local:// file protocol for offline pages
│   │   ├── navigationPolicy.ts allow/deny navigation + window-open policy
│   │   ├── windowSizing.ts    DIP geometry clamped to work area
│   │   ├── bossKey.ts         globalShortcut boss-key service
│   │   ├── ipcHandlers.ts     every IPC channel registered here (only here)
│   │   └── archive/           comic archive probe + extraction tiers
│   │       ├── types.ts / probe.ts / guards.ts / runner.ts / comicArchive.ts
│   │       └── adapters/      winrar.ts, sevenZip.ts, bsdtar.ts (shared.ts helpers)
│   └── workers/
│       └── cbzWorker.ts       worker_threads CBZ packing (never blocks main/UI)
├── preload/
│   └── index.ts           contextBridge `DesktopBridge` surface.
│                          Channel constants are INLINED here (sandboxed
│                          preloads cannot import shared code) — keep them
│                          manually in sync with src/shared/ipc.ts.
├── shared/                isomorphic modules (no electron, no node:*, no DOM)
│   ├── types.ts           all shared types: settings, gallery, IPC payloads
│   ├── ipc.ts             channel/event registry + DesktopBridge interface
│   ├── cdn.ts             mirror pools, deterministic rotation, URL enrichers
│   ├── filterEngine.ts    hard-filter rules, search-query shaping, blacklist sync
│   └── deepLink.ts        nhentai URLs + nhreader:// scheme parser
├── renderer/              React UI (Vite root)
│   ├── index.html           CSP lives here; main.tsx entry
│   ├── main.tsx / App.tsx   shell: top bar, dock, pills, drawer, overlays
│   ├── app/                 pure renderer helpers (unit-testable by design):
│   │                        route.ts, useRoute.ts, scrollMemory.ts,
│   │                        feedPaging.ts, readerPaging.ts, galleryMeta.ts,
│   │                        tagQuery.ts, accountSync.ts, randomGallery.ts,
│   │                        formatBytes.ts, windowControls.ts
│   ├── pages/             Dashboard, Discover, Browse, Gallery, Reader,
│   │                      Library, Settings + TagChip, TagBrowser, formAtoms,
│   │                      FiltersPage/FiltersWindow, BlacklistWindow
│   ├── components/        MirrorImage, GalleryCard, DownloadQueueDrawer,
│   │                      WindowControls, PinLock, BossScreen, ErrorBoundary
│   ├── i18n/              12 locales (en canonical) + provider
│   └── styles/            _tokens.scss (only place colours are defined),
│                          global.scss; pages use *.module.scss
├── installer/             custom Setup shell (own mini-Electron app)
    ├── main.cjs           detection, engine spawn, silent passthrough, CDP gating
    ├── preload.js         plain .js (sandboxed preloads must not be .cjs)
    ├── renderer/          index.html + app.js + styles.css (no bundler) + assets/
    ├── nsis/engine.nsi    silent install engine (makensis)
    ├── launcher/Launcher.cs  C# stub embedding the payload zip
    └── package.json       staging manifest source

scripts/                   modular .mjs tooling over a shared kernel
├── _common.mjs            logging, dry-run, direct JS-bin resolution, phases
├── build/                 all (pipeline) · renderer · electron · package · installer
├── check/                 typecheck (both TS projects) · lint (warnings fail)
├── dev/                   start (renderer+electron) · renderer · electron · wait-and-electron
├── clean/dist.mjs         delete generated output only
└── release/               per-OS runner wrappers (_runner.mjs + win/mac/linux launchers)

build/
├── icons/                 full branding icon tree (tracked): ico/icns/png/linux hicolor
├── entitlements.mac.plist tracked macOS entitlements
├── app/                   gitignored packager output (payload/, dmg/deb/tarball)
└── installer/             gitignored installer staging/payload/release

portal/                    Obsidian-theme docs site (CNAME, _config.yml,
                           _docs/{user,developer}, _pages, _layouts, _sass,
                           assets, scripts/build-pages.mjs, THEME.md)
.github/                   workflows + branding kit + issue templates + labels
```

Two TypeScript projects, checked independently:

- `tsconfig.json` — renderer + shared (`moduleResolution: bundler`, aliases
  `@/*` → `src/renderer/*`, `@shared/*` → `src/shared/*`).
- `tsconfig.electron.json` — main + preload + shared (`CommonJS`,
  `rootDir: src`, `outDir: dist-electron`, entry `dist-electron/main/index.js`).
