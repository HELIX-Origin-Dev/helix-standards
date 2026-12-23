---
title: "Electron Standards — Architecture & Platform Layer"
description: "Electron standards: IPC contract model, cross-OS platform layer, and main-process services."
slug: "electron/architecture"
category: "Electron Standards"
weight: 2
---
> **Legacy scope:** these pages mirror `skills/electron/SKILL.md` for remaining Electron apps. Current apps are Tauri v2 template apps — see [Tauri App Standards](/skills/tauri/). Shared coding topics live in the primary Coding standards ([Global Standards](/rules/global-standards/)).

## 3. IPC contract model

- `src/shared/ipc.ts` is the single registry: every channel/event name and payload type lives there. No IPC string literals anywhere else in `src/`.
- `src/preload/index.ts` inlines the channel constants (sandboxed preloads cannot import the shared registry) — treat drift between the two copies as a bug; update both together.
- `ipcHandlers.ts` registers **every** channel from the contract and nothing outside it. Services are constructed at the composition root (`main/index.ts`) and injected through narrow structural interfaces (dependency inversion between services: e.g. the API client declares `AuthProvider` + `AuthFetch`; auth declares `SessionShield`).
- Compile-time contract assertions in the implementing file (`type Assert<T extends true> = …`) so interface drift fails compilation, not runtime. Zero runtime cost; keep them in `src/` so both TS projects check them.
- Events broadcast from service callbacks (download progress, auth changed, ad-shield updates, boss key, deep links) — never poll from the renderer.
- **Deferred sections have no channels.** A channel enters the registry only when its service ships. Where not-yet-built code is called from live code (e.g. a download manager invoking an interactive-download or save-manager seam), keep an honest service-level stub that rejects or no-ops *with a clear message* so callers fail over cleanly — never a fake success, never a hanging promise, never a dead IPC channel kept "for later".

## 4. Cross-OS platform layer

- `process.platform` appears **only** in `src/main/platform/`. Everything else calls `getPlatform()`.
- Adapters: `windows.ts` / `macos.ts` / `linux.ts` over `common.ts`; `index.ts` maps the Node platform string to an adapter id and caches it.
- Names that may travel between machines use `portableFileName`; local artifacts use per-OS conventions (app-data/logs/cache dirs per OS: `%LOCALAPPDATA%`, `~/Library/…`, XDG). Logs and data land in the conventional per-OS locations so support can point users at them.
- Window chrome differs per OS (macOS native traffic lights; Windows/Linux custom flush-right controls; KDE lets the WM decorate) — driven by the adapter, not scattered `if (isWin)` checks in feature code.

## 5. Main-process services (inventory)

| Service | Responsibility |
|---|---|
| `store.ts` (LocalStore) | Settings + library persistence; serialized writes (last update wins); settings normalisation with per-key fallbacks; PIN via `safeStorage` (async APIs only — sync trio removed everywhere) |
| `nhentaiClient.ts` | Catalog API; rate limiting with single retry on 429 (never unbounded); CDN config discovery; User-Agent derived from app name/version |
| `apiCache.ts` | Two-tier cache: in-memory `Map` + persistent JSON file, separate memory/disk TTLs, disk-hit promotion, user-scoped keys, debounced atomic writes |
| `authService.ts` | Account session (cookie handling), Cloudflare challenge surfacing as a typed error (no silent hangs), shield window |
| `downloadService.ts` | Download queue (concurrency, throttle, retries with backoff); folder-of-images and CBZ output; metadata sidecars; offline playable records; CBZ packing delegated to the worker |
| `cbzReader.ts` | Streaming ZIP read: central directory only, stream single entries, never extract everything to disk |
| `cbzWriter.ts` + `workers/cbzWorker.ts` | CBZ packing off-thread (`worker_threads`) |
| `archive/` | Non-ZIP formats (CBR/CB7) in tiers: installed archiver adapters (WinRAR, 7-Zip, bsdtar — probed independently, silent stderr) → bundled 7z floor. `guards.ts` blocks symlink/reparse escapes and partial-write leftovers. OS file associations are never trusted |
| `adblocker.ts` | Session request interception; stats surfaced to the title-bar pill |
| `localProtocol.ts` | `nh-local://page/<encoded path>` and `nh-local://cbz/<path>?entry=` serving offline pages/covers to the renderer |
| `navigationPolicy.ts` | Deny-all web permissions, navigation allowlist, `setWindowOpenHandler → deny` for in-app windows, external links via AdShield-aware opener |
| `windowSizing.ts` | Clamp initial window geometry to the work area in DIP (Electron speaks DIP; e.g. 1366×768 @150% ≈ 910×512 DIP workspace) before first paint |
| `bossKey.ts` | `globalShortcut` registration in main; hide/show all windows; renderer overlay (`BossScreen`) synced via contract event |
| `appLogger.ts` | `electron-log` wrapper; separate dev/prod level keys (`devLogLevel` default `info`, `prodLogLevel` default `null` = silent); applied at startup and on settings change; main-only, never break startup |
| `appDirectories.ts` | Resolves data/logs/cache dirs through the platform adapter |

**Threading rule:** no CPU-heavy work on the UI or main thread. Work runs on `worker_threads` (CBZ packing), async libuv operations (zlib inflate, fs/network IO), or child processes (archive CLIs) only.

**Bundled-main caveat:** with the esbuild single-file bundle (§13), a `worker_threads` entry is no longer separately addressable by path. Either ship the worker as an explicit extra bundle entry (and asar-unpack it, §14), or run the task in-process with streaming APIs (never whole-file buffering) and record the deviation + rationale in the project's HANDOFF. LZ's `fsTasks` (streaming hash, async walks) is the documented example of the second path; profiling proof is required to switch back.
