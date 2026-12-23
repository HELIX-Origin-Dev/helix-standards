---
title: "Electron Standards — Principles & Layout"
description: "Electron standards: principles, repository layout, and the bump-scope rule."
slug: "electron/principles-and-layout"
category: "Electron Standards"
weight: 1
---
> Org-wide Electron baseline for **remaining (legacy) Electron apps**. Current desktop/mobile apps are Tauri v2 template apps — see [Tauri App Standards](/skills/tauri/). Start from this structure, shell, platform layer, IPC model, tooling, packaging, installer, portal, and automation for any HELIX Electron app; replace only the domain services/features.
>
> **This guide is a living baseline, not a lock-in.** Where a project needs something different, make the change deliberately, record why in that project's own roadmap/handoff, and update this guide when the pattern itself is superseded — the guide follows the code, never the other way around.
>
> **Layering:** the primary **Coding standards** (`rules/helix-standards.md`) govern every shared coding topic — purpose naming, modular structure, shared helpers, purity, honest stubs, state/background work, startup budgets, error/logging discipline, comments, scripts/tooling, dependency/toolchain discipline, configuration/secrets, and verification economy. These Electron pages contain only Electron-specific mechanisms and defer there by reference.

## 1. Principles

Shared coding topics (purpose naming, modular structure, shared helpers, purity, honest stubs, state/background work, startup budgets, error/logging, comments, scripts/tooling discipline, dependency/toolchain discipline, configuration/secrets handling, verification economy) are governed by the primary Coding standards in `rules/helix-standards.md` — not restated here. The bullets below are the Electron-specific principles that remain local to this skill.

- **Cross-OS from day one.** Windows, macOS, and Linux are designed and verified in every section, not bolted on at the end; packaging happens on the target OS (no cross-packaging).
- **Version derivation (Electron mechanism).** The root `VERSION` file is the version source of truth, mirrored in `package.json`; the build scripts, packager, and installer all derive from it (the single-source rule itself is in the Coding standards).
- **Secrets custody (Electron mechanism).** Credentials live in OS secure storage via `safeStorage` (§9) or gitignored org env files; CI receives them from org-level GitHub secrets (visibility `ALL`), staged into runner temp only and deleted afterwards.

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

- `tsconfig.json` — renderer + shared (`moduleResolution: bundler`, aliases `@/*` → `src/renderer/*`, `@shared/*` → `src/shared/*`).
- `tsconfig.electron.json` — main + preload + shared (`CommonJS`, `rootDir: src`, `outDir: dist-electron`, entry `dist-electron/main/index.js`).
