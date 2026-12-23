---
name: electron
description: HELIX Electron app standards — shell & Modern-XP design, packaging, installers, publish-first releases with in-workflow per-platform packaging, and verification (canonical detail behind rules/helix-standards.md Electron bullets)
---

Use when building, packaging, releasing, or auditing a HELIX Electron app (Windows/macOS/Linux desktop).
> Org-wide Electron baseline originally extracted from the **NH Reader**
> rebuild and now shipped across **NH Reader**, **R34V Player**, and
> **LZ Launcher**. Start from this structure, shell, platform layer,
> IPC model, tooling, packaging, installer, portal, and automation for
> any HELIX Electron app; replace only the domain services/features.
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

## 3. IPC contract model

- `src/shared/ipc.ts` is the single registry: every channel/event name and
  payload type lives there. No IPC string literals anywhere else in `src/`.
- `src/preload/index.ts` inlines the channel constants (sandboxed preloads
  cannot import the shared registry) — treat drift between the two copies
  as a bug; update both together.
- `ipcHandlers.ts` registers **every** channel from the contract and
  nothing outside it. Services are constructed at the composition root
  (`main/index.ts`) and injected through narrow structural interfaces
  (dependency inversion between services: e.g. the API client declares
  `AuthProvider` + `AuthFetch`; auth declares `SessionShield`).
- Compile-time contract assertions in the implementing file
  (`type Assert<T extends true> = …`) so interface drift fails compilation,
  not runtime. Zero runtime cost; keep them in `src/` so both TS projects
  check them.
- Events broadcast from service callbacks (download progress, auth changed,
  ad-shield updates, boss key, deep links) — never poll from the renderer.
- **Deferred sections have no channels.** A channel enters the registry
  only when its service ships. Where not-yet-built code is called from
  live code (e.g. a download manager invoking an interactive-download
  or save-manager seam), keep an honest service-level stub that rejects
  or no-ops *with a clear message* so callers fail over cleanly — never
  a fake success, never a hanging promise, never a dead IPC channel
  kept "for later".

## 4. Cross-OS platform layer

- `process.platform` appears **only** in `src/main/platform/`. Everything
  else calls `getPlatform()`.
- Adapters: `windows.ts` / `macos.ts` / `linux.ts` over `common.ts`;
  `index.ts` maps the Node platform string to an adapter id and caches it.
- Names that may travel between machines use `portableFileName`; local
  artifacts use per-OS conventions (app-data/logs/cache dirs per OS:
  `%LOCALAPPDATA%`, `~/Library/…`, XDG). Logs and data land in the
  conventional per-OS locations so support can point users at them.
- Window chrome differs per OS (macOS native traffic lights; Windows/Linux
  custom flush-right controls; KDE lets the WM decorate) — driven by the
  adapter, not scattered `if (isWin)` checks in feature code.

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

**Threading rule:** no CPU-heavy work on the UI or main thread. Work runs
on `worker_threads` (CBZ packing), async libuv operations (zlib inflate,
fs/network IO), or child processes (archive CLIs) only.

**Bundled-main caveat:** with the esbuild single-file bundle (§13), a
`worker_threads` entry is no longer separately addressable by path.
Either ship the worker as an explicit extra bundle entry (and
asar-unpack it, §14), or run the task in-process with streaming APIs
(never whole-file buffering) and record the deviation + rationale in
the project's HANDOFF. LZ's `fsTasks` (streaming hash, async walks)
is the documented example of the second path; profiling proof is
required to switch back.

## 6. Renderer shell & UI

**Shell** (`App.tsx`): frameless-feeling top bar + icon-only bottom dock
(Dashboard / Discover / Search / Library / Settings; titles in
tooltips/`aria-label`s only — visible text labels on dock buttons
clutter the dock and are not used), Back button with per-route state
restoration, search as a dock destination page (never a titlebar
form; deep-link/`#code` pasting lives in that page's search field),
per-OS window controls, PIN lock overlay, error boundary, full-bleed
reader.

**Dock: one sanctioned shape.** The full-width **bottom bar** as
built for LZ Launcher is the org-wide standard — its style and size
are normative (reference implementation: lz-launcher's app shell):
fixed stripe spanning the window width, border-top, icon-only
buttons with tooltips/`aria-label`s and count badges, in-flow
(content never scrolls underneath). Normative metrics (LZ values):
**53px total height** — 1px border-top + 8px vertical padding +
36px-tall buttons (44px wide, 20px icons), 8px gaps. The floating pill dock is
retired; every app aligns to the bottom bar at these dimensions.
Consistency across apps is the point — one chrome, everywhere.

**Standardize everything shareable.** The dock is one instance of
the general rule: frame and titlebar (drag regions, caption-button
size/style), window border, default/minimum window size and
geometry clamping, maximize/restore handling, and any other shell
behavior that can be shared across apps **is** a standardized
feature with normative values in this document — implemented
identically in every app, never per-app improvisation. When an app
needs a deviation, the standard changes first, then all apps.
Normative shell metrics (LZ reference values, identical everywhere):
titlebar height **44px** (`$titlebar-height` token, zero vertical
padding — content centered), custom caption/window-control buttons
**38×28px**, brand mark 22px, window defaults 1280×840 clamped to
the work area via the shared `clampWindowGeometry`.

**The titlebar stays minimal.** It carries only the brand, Back,
and window controls (plus transient status that needs at-a-glance
visibility, e.g. a Cloudflare-challenge warning). Everything else
gets a proper home instead of titlebar furniture: search lives on
the catalog/browse page that consumes it, profile/account is its
own destination, and feature toggles (SFW blur, queue, filters)
live on the pages/settings that own them. LZ Launcher is the
reference: no search box, profile, or toggles in its titlebar —
each feature sits on the page where it belongs. Siblings align;
a crowded titlebar is a defect, not a convenience.

**Navigation model** (`app/route.ts` + `useRoute.ts` + `scrollMemory.ts`):
route is a typed value, not a URL string; the history stack preserves
per-route UI state (scroll position, filters, page) so Back from
Gallery/Reader returns exactly where the user was.

**Visual language: modern-XP (the installer is the reference).** All
surfaces — apps and Setup installers alike — share the modern-XP
design language: a contemporary modification of classic XP (Luna)
bevels and gradients, softened and mixed with flat plastic tones.
The full locked palette is specified in §7 (Modern-XP palette) —
tokens, sunken bevel system, gloss blends, radii, and fonts are
normative and identical across apps and installers; the installer
rendition is the reference implementation and apps mirror it
element-for-element (a partial application is a defect: this
design only reads correctly at 100% coverage). Changes to the
language land in the shared tokens/styles of every app and
installer in the same pass.

**Title-bar status pills (retired as a pattern):** the crowded
topbar of status pills (SFW blur toggle, download-queue, blacklist
count, AdShield state, account button) is superseded by the minimal
titlebar rule above — those affordances move to their owning pages
(Settings sections, Library downloads tab, Profile destination).
Only genuinely transient warnings (e.g. Cloudflare challenge) may
surface in the titlebar, and they link to the owning surface rather
than duplicating its controls.

**Pages:**

- **Dashboard** — stat cards (favourites, collections, history, downloads
  with size, AdShield blocks, cache size) + Continue Reading, active/recent
  downloads, recent favourites panels; purpose-sized with designed empty
  states. Random quick-action button.

**Design patterns are standards; expressions stay per-app.** Patterns
like the feature-rich dashboard (stat cards, continue/recent rails,
active downloads, quick actions, designed empty states) are shared
org-wide — but each app applies them uniquely to its own service and
data: LZ Launcher's dashboard is the reference example of the pattern
done completely, yet NH Reader's and R34V Player's dashboards are
their own. Standardize the pattern and its quality bar, never clone
another app's content. This holds for **every dock-hosted page**
(Discover/Browse, Library, Downloads, Settings, Profile, …): each
page type has a shared design pattern — purpose, layout density,
filter/toolbar placement, card/grid treatment, empty states — and
each app designs its instance of that page uniquely around its own
service. Same skeleton of quality, different flesh per app.
- **Discover** — Popular pinned to one row of five (no pagination); Latest
  shows two rows of seven, backfilled from following server pages so
  filtering never leaves ragged rows.
- **Browse** — full catalog browsing, fixed seven-across × three rows,
  targets exactly 21 visible items via backfill (`feedPaging.ts`).
- **Gallery** — cover/pages preview grid (expandable), local + account
  favourite toggles, collections picker with inline create-and-add, related
  galleries, explicit CBZ/Folder download buttons with live status,
  continue-at-page labels from reading history.
- **Reader** — full-bleed; modes/fit/webtoon paging (`readerPaging.ts`),
  keyboard-driven HUD, scrubber.
- **Library** — one destination, internal tabs: local favourites, account
  favourites, history (resume at page), collections (open/remove/move/
  export/import), downloads (live per-page progress). No separate routes.
- **Settings** — Appearance (dark/light/system), Filters and Blacklist
  sections hosting the child windows, Privacy (deep links, boss key, SFW
  blur), Download queue presets, account sync, Debug log toggle.
- **Filters / Blacklist** — not routes: overlay windows hosted from
  Settings (`FiltersWindow`/`BlacklistWindow` components over
  `FiltersPage` content). Tag chips cycle **off → filter → block → off**
  (`TagChipState` in shared code); blacklisted tags are greyed out and
  unselectable as filters until removed from the blacklist section.
- **DownloadQueueDrawer** — live jobs with progress/speed, retry
  countdowns, clear-finished, queue presets; opened from the title-bar pill.

**Components:** `MirrorImage` (mirror fallthrough on failed loads),
`GalleryCard`, `WindowControls`, `PinLock`, `BossScreen`, `ErrorBoundary`,
`TagBrowser` (by-type tag/artist/character browsing with type pills),
`formAtoms`.

**Pure helpers** (`renderer/app/`): keep renderer logic Electron-free and
exported from small modules — route model, scroll memory, feed paging,
reader paging, gallery meta, tag query, account sync, random pick (explicit
press only, filter/blacklist-respecting retry past blocked draws), byte
formatting, window-control layout. Random is an **action**, never a page.

**Backfilled feeds pattern:** when filtering is client-side, keep fetching
server pages until the visible-row target is met, so fixed grids never show
short rows. Page-count bounds and language/tag rules are enforced
client-side regardless of server hints.

## 7. Styling & appearance

- Design tokens live **only** in `renderer/styles/_tokens.scss`; nothing
  outside that file hard-codes a colour (fallbacks in `var(--x, #hex)` are
  acceptable). `global.scss` + per-page `*.module.scss` (Modular SCSS).
- Appearance is persisted (`colorScheme: 'dark' | 'light' | 'system'`) and
  applied via CSS custom properties; system follows `prefers-color-scheme`.
- **Modern-XP palette (locked, identical in every app + installer):**
  classic-XP bevel/gradient anatomy softened with modern styling and
  flat plastic (matte) tones. The design only reads at 100% element
  coverage — panels, buttons, bars, inputs, progress, chips, badges,
  captions, dock keys all carry it; a leftover flat element is a defect.
  - *Content ground:* solid `--color-bg` — darker than every element
    on it (dark `#090b12`; light `#eef1f7`). No frame gradient behind
    app content.
  - *Palette (dark / light):* bg-raised `#10131f`/`#ffffff`, surface
    `#141827`/`#e6ebf3`, surface-hover `#1b2033`/`#dbe3ef`,
    surface-active `#232942`/`#c9d4e6`; border `rgba(148,163,184,.12)` /
    `rgba(71,85,105,.16)`, border-strong `.26`/`.32`; accent `#f43f5e` /
    `#e11d48`, accent-hover `#fb7185`/`#be123c`, accent-deep `#be123c` /
    `#9f1239`, accent-soft `rgba(244,63,94,.14)`/`rgba(225,29,72,.1)`;
    text `#f8fafc`/`#131627`, muted `#b6becf`/`#475569`, subtle
    `#94a3b8`/`#64748b`; blue `#38bdf8`/`#0284c7`, indigo
    `#818cf8`/`#6366f1`, success `#86efac`/`#16a34a`, warning
    `#fcd34d`/`#d97706`, danger `#f87171`/`#dc2626`.
    Bar edges: dark `rgba(0,0,0,.55)` / light-catch
    `rgba(248,250,252,.08)`; light theme `rgba(15,23,42,.18)` /
    `rgba(255,255,255,.85)`.
  - *Sunken bevel system (the core):* elements sit **engraved** in
    the surface and pop from the darker content via inset edges —
    bevel token = `inset 0 2px 5px rgba(0,0,0,.45)` (top groove) +
    `inset 0 -1px 0 rgba(248,250,252,.10)` (bottom catch-light) in
    dark (light theme: `rgba(15,23,42,.16)` / `rgba(255,255,255,.75)`);
    pressed deepens the same groove. **No bubble look:** no outer
    drop shadow on buttons/keys, no press translation, no glossy
    raised highlights. Panels keep only their framing shadow where
    the installer version has one (modals/popovers).
  - *Gradients / color blend:* panel = `180deg bg-raised → surface`.
    Gloss blend (flat-plastic dialed): white `.12` at 0% → `.03` at
    45% → black `.08` at 100% (strong hover: `.20`/`.05`/`.10`) —
    used as hover lightening and over filled accents (progress
    fills, badges, chips, primary keys), never as a raised bubble
    sheen at rest. Primary key body = `accent-hover 0% → accent 48%
    → accent-deep 100%`.
  - *Bars (installer renditions verbatim):* top bar `bg-raised →
    surface` + `inset 0 1px 0 bar-edge-light, inset 0 -2px 0
    bar-edge-dark`; bottom bar `surface → bg-raised` + mirrored
    insets; strong hairline on the inner edge.
  - *Keys/buttons:* radius **4px**, solid surface (secondary) or
    accent blend (primary), `bar-edge-dark`/`accent-deep` border,
    sunken bevel; hover = gloss-strong blend + accent border;
    active/pressed = deeper sunken groove. Caption keys 38×28px;
    **close is the red candy key** (primary recipe at rest).
    Dock keys: transparent at rest, gloss-hover raised-light,
    sunken when active; dock glyphs are Lucide soft-filled
    (`fill: currentColor`, opacity `.18` rest / `.38` active).
  - *Inputs/selects/textareas:* surface fill, strong border,
    inset-pressed sunken well, radius 4px. *Progress:* sunken
    track (radius 4px), gloss-blended accent/success/danger fill.
  - *Radii:* keys/inputs/captions/progress **4px** (`$radius-sm`);
    panels/cards/modals **12px** (`$radius-lg`); heroes 16px;
    pills/chips/badges full-round (the modern part of the mix).
  - *Type:* UI/body **Tahoma** (the XP UI face) → `'Segoe UI'` →
    system-ui; display/headings/brand **Trebuchet MS** (the Luna
    title-bar face) → Tahoma → Segoe UI; mono unchanged
    (`Cascadia Code` stack). Segoe-first stacks are the Vista-era
    anachronism to avoid.
- Icons are real sized SVGs (Lucide) in-app; window/taskbar/exe surfaces use
  correctly-sized PNGs/ICO from the branding kit (packed ICOs render
  inconsistently in-app — ICO is for shortcuts/exe only).
- **Every Markdown/portal image is theme-aware** (`<picture>` with
  dark/light `source` elements) — no lone single-variant images anywhere
  in the repo. Badges (dynamic shields.io SVG) are the only exception.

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

## 14. Packaging (no electron-builder)

Custom packager (`scripts/build/package.mjs`), deliberately without
electron-builder (its tree pulls the `inflight`/`rimraf@2`/`glob@7` chain):

1. Stage `dist/` + `dist-electron/` + lockfile-resolved production
   dependency closure (resolved the way Node does, nested conflicts intact).
2. `@electron/asar` → `resources/app.asar`; copy Electron binary, rename.
   **Anything loaded by filesystem path must be asar-unpacked**:
   native `.node` addons (loader cannot dlopen from asar), spawned
   spawned helper binaries live outside asar entirely (staged into
   `resources/bin/` — see "Bundled external tools" below), and assets read by absolute
   path. Prefer an explicit post-asar copy into
   `app.asar.unpacked/` over glob patterns (unreliable over Windows
   paths). Verify in the packaged payload: the unpacked binary
   exists and actually launches/spawns from its unpacked path —
   presence in `node_modules` is not proof.
3. Stamp Windows exe icon + version info with pure-JS `resedit` (rcedit is
   archived/unmaintained). macOS: assemble `.app` (copy template
   `Resources` **and `Frameworks`**, rename executable, write `Info.plist`
   with bundle id + URL scheme, copy `icon.icns`).
4. Flip fuses with hardened defaults (`RunAsNode` off, cookie encryption
   on, env-var/inspect off, `OnlyLoadAppFromAsar` on,
   `GrantFileProtocolExtraPrivileges` **required true** — without it the
   renderer’s ES-module bundle is CORS-blocked over `file://`).
5. Per-OS distributables on the native host only (cross-packaging refused):
   macOS DMG via `hdiutil` (app + Applications symlink + background art);
   Linux `.deb` (`/opt/nh-reader`, desktop entry, hicolor icons,
   maintainer scripts) and portable `.tar.gz`.

**Bundled external tools** (the standard way to ship a native helper —
7-Zip in LZ Launcher; FFmpeg in r34v-player is the next candidate):
pin the official upstream release set by version **and SHA-256**; the
packager downloads it once into gitignored `build/tools-cache/`,
verifies the hash (fail loud on mismatch), unpacks with a build-time
tool only, and stages the executables into `resources/bin/`
(`Contents/Resources/bin/` on macOS) — never inside asar, never
downloaded at runtime by the app. Ship the upstream license file(s)
plus a small `PROVENANCE.txt` (version, source URL, SHA-256) alongside
the binaries. Runtime resolution order, where applicable: a capable
already-installed tool may be probed first (e.g. LZ's extractor tiers:
installed archiver → bundled set → OS handler), but the bundled set
guarantees the capability with zero user setup. Build-time unpacker
dependencies (e.g. `7zip-bin` used only to unpack the Windows 7-Zip
installer) are `devDependencies` and must never ship or be spawned by
the shipped app. Verify in the packaged payload that the staged
binary launches (`<bin> --version`/`i` banner) from its real path.

Outputs: unpacked layout at `build/app/payload/`; distributables in
`build/app/`. App version always from root `VERSION` (staged manifest,
exe/bundle stamping).

## 15. Installer (custom Setup shell + embedded NSIS engine)

Architecture: an XP-fluid Electron wizard shell (`src/installer/`) drives a
silent embedded NSIS engine; the whole payload is packed into **one
portable signed exe** by a C# launcher stub.

- **Shell** (`main.cjs`/`preload.js`/plain renderer — no bundler, sandboxed
  preload is plain `.js`): top/bottom bars, full-height sidebar with
  committed generated art, content bevel; follows system light/dark.
  Detects existing installs from the registry — including legacy NSIS
  installs, whose uninstall key is reused for in-place updates under one
  entry. Detected installs get **Update / Repair / Uninstall** choices
  (license age-gate skipped); fresh installs walk license → destination →
  shortcuts. An explicit **remove-all-files-and-data toggle** is the only
  path that deletes user data; update/repair/uninstall preserve settings,
  library, and downloads. Shell copy is **standardized across installers**:
  identical wording everywhere, only the app name and versions substitute
  (welcome, detected-install notice, maintenance prompt); unknown detected
  versions read “unknown version”, never a raw `null`.
- **Engine** (`nsis/engine.nsi`): silent-always; custom params
  `/INSTALLDIR=`, `/DESKTOP=0|1`, `/UNINSTALLKEY=`, `/LOG=` (milestone lines
  the shell tails for progress). Copies files, writes shortcuts + uninstall
  entry (Start Menu shortcut always lives under `$SMPROGRAMS\${APP_PUBLISHER}\<App Name>.lnk`,
  where `APP_PUBLISHER` is passed from `package.json` `author`, i.e.
  `HELIX Origin`; upgrades clean up any legacy `$SMPROGRAMS\<App Name>`
  shortcut/folder). Its generated uninstaller removes only the install dir,
  the app's own shortcuts, and uses non-recursive `RMDir "$SMPROGRAMS\${APP_PUBLISHER}"`
  so sibling publisher shortcuts stay intact.
- **Single-file exe (split extraction + runtime cache):** a `csc`-compiled
  launcher (`src/installer/launcher/Launcher.cs`, assembly version from
  `VERSION`) embeds split resources (`embedded.zip` Electron runtime keyed
  by `runtimeStamp`, standalone `app.asar` installer UI keyed by `appStamp`,
  `engine.exe` NSIS engine keyed by `engineStamp`, and `stamp.txt`). It
  caches the Electron runtime under `%LOCALAPPDATA%\HELIX-Origin\<App>
  Setup\runtime-<runtimeStamp>\` (showing a minimal splash only when the
  runtime archive actually needs extracting — reused across releases on
  the same Electron version), refreshes the tiny `app.asar` in place,
  launches the Setup window immediately, and unpacks `engine.exe` via
  `--extract-engine` into `engines/<engineStamp>/` while the Welcome page
  displays a preparing-installation progress bar (gating `Next` until
  ready; silent `/S` waits automatically). Forwards all arguments (incl.
  silent `/S`, `/DIR=`) and propagates exit codes.
- **Build** (`scripts/build/installer.mjs`): guarded to run only after
  packaging and refuses stale payloads (app sources newer than
  `app.asar` → fail). Signs engine before embedding and final exe after
  compiling (`--sign`): org cert via `osslsigncode`, password via
  `-readpass` file only, never logged. Tool/cert resolution is env-first
  (`MAKENSIS`, `OSSLSIGNCODE`, `CSC`, `HELIX_CODESIGN_PFX`,
  `HELIX_CODESIGN_PASSWORD`) — never machine paths. The NSIS-generated
  uninstaller remains unsigned pending a signing-stub workflow.
- **NSIS plugins:** beneficial engine plugins are part of the
  standard and are adopted **org-wide in the shared engine**, never
  per-app divergently. Evaluation criteria: the plugin solves a
  real engine defect (not cosmetic), ships a maintained
  Unicode/x86-unicode build, and its license permits bundling.
  Currently adopted/endorsed:
  - **LockedList** (3.0.0.4, Afrow Soft Ltd) — silent-search gate at
    the top of both the install and uninstall sections: if a running
    instance locks the app exe, the engine logs the locker, exits
    non-zero (message box when non-silent), and aborts **before any
    file is touched** — never a half-overwrites or silently
    half-deleted install. Observe-only: the callback never closes
    anything.
  - **WinShell** (20121005, Anders) — `SetLnkAUMI` stamps the
    shortcuts with the app's explicit runtime AppUserModelId so
    taskbar grouping, pinned icons, and notifications resolve to the
    app; uninstall uses `UninstAppUserModelId`/`UninstShortcut`
    cleanups. The stamp value is **extracted from the main-process
    source** (`app.setAppUserModelId(...)` in `src/main`) at build
    time so it can never drift from the runtime identity; apps with
    no explicit runtime ID pass no stamp define and their shortcuts
    stay unstamped (never stamp an ID the app does not also claim).
  - Explicitly not adopted: DumpLog (engine already logs milestones
    to a shell-tailed file) and SimpleBg (the Electron wizard owns
    all installer UI). Revisit when the underlying need changes.
  Plugin binaries are staged outside repos (machine-level tool
  dir); resolution at build time is env-only per the
  no-machine-paths rule (`LOCKEDLIST_PLUGIN_DIR` /
  `WINSHELL_PLUGIN_DIR` = the plugin's `x86-unicode` dir, or
  `NSIS_PLUGIN_DIR` = the tool-dir root, set in the dev-host
  environment) — no plugin DLLs are committed into app repos.
  Absent env (CI runners stage nothing) the engine compiles with
  every plugin call guarded out; an env var set but pointing at a
  missing DLL is a hard build error.
- **Assets:** sidebar/DMG art is committed generated output under
  `src/installer/renderer/assets/`; **all brand imagery is generated by
  the global branding kit generator, which lives outside every repo —
  there are no per-repo image-generation scripts at all.** Repos only
  copy in and consume the generator's committed outputs (icons likewise,
  under `build/icons/`; DMG backgrounds are the kit's
  `dmg/dmg-background-{dark,light}.png`, 540×380, copied into
  `src/installer/renderer/assets/`). The
  installer **sidebar base collage is shared across the org's
  adult-content apps** (identical graded dark/light variants of one base
  image; the per-app branding — logo, name, features — is HTML the Setup
  shell overlays at runtime, never baked into the image),
  chosen because it reads fittingly without being explicit.

## 16. Portal & docs site

- Obsidian-theme portal: `portal/_config.yml` + `_docs/{user,developer}` +
  `_pages` + `_layouts`/`_sass`/`assets` + `portal/scripts/build-pages.mjs`
  (zero-install assembler; js-yaml/marked vendored; copies CNAME, config,
  assets, data into `_site/`).
- `portal/_site/` and `portal/data/*.json` are gitignored build output.
- Every branding image in any Markdown file is theme-aware (`<picture>`);
  portal banner markup survives the build verbatim.
- **Catalog categories & health metadata come from `.github/hub.json`.**
  The canonical category set is `Apps`, `Windows Tools`, `Developer Tools`,
  `Organization` (published at `https://health.helix-origin.club/tags`,
  schema at `https://health.helix-origin.club/hub.schema.json`). Every
  repo ships `.github/hub.json` with its top-level `category` (required
  even when `"exclude": true`, since `exclude` is portal-display-only
  and never removes health monitoring). **`helix-cat-*` GitHub topics are
  retired** — topics are discovery/passthrough metadata only, while
  `.github/hub.json` is the sole categorization source of truth.
- **Health endpoints:** consult `https://health.helix-origin.club/openapi.json`,
  `/hub.schema.json`, `/hub.json`, `/tags`, and `/heartbeat` (last-run
  age/ok of the 5-minute health cron) — prefer them over scraping the
  rendered health page.

## 17. GitHub automation & workflows

- Org automation suite per repo: labeler (`.github/labeler.yml`), label
  sync from `.github/labels.yml`, issue templates, PR template, `CODEOWNERS`,
  dependabot (npm + actions variants) with auto-merge for patch-only safe updates,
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
   and never packages — its retired packaging profile is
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
  that may host a test suite — organized per framework under
  `tests/{node,electron,powershell}/` plus `tests/shared/`, parameterized
  per target repo and built up on demand. Boot/smoke verification is the per-repo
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

## 18. Repo root files & gitignore standard

- Mandatory root set: `README.md`, `LICENSE`, `CHANGELOG.md` (Keep-a-Changelog
  + SemVer; `Unreleased` drained into dated sections at release),
  `SECURITY.md`, `CODE_OF_CONDUCT.md`, `.gitignore`, `VERSION`.
- Required `.github/hub.json` (aligned with
  `https://health.helix-origin.club/hub.schema.json`): per-repo hub &
  health-worker config — `$schema`, `exclude`, `display_name`,
  `abbreviation`, `category` (required), `fallback_description`, `featured`
  (flagship/spotlight), `docs_title`/`docs_url`, optional `host`/`path`,
  `platforms`, `topics` (discovery only; no `helix-cat-*`), and card image
  **source** paths in-repo (`icon`, `icon_light`, `preview_image`,
  `preview_image_light`). Both the hub build and the Cloudflare health
  worker (`/hub.json`) fetch it per repo (hub.json wins per field;
  `exclude` hides portal display only, never health monitoring), and the
  hub converts named image sources to card WebPs (256×256 icons,
  1280×640 previews, dark+light).
- `.gitignore` uses the grouped box-drawing format (Dependencies / Build
  output / Caches / Secrets / Logs / Tests / Editors / Agent artifacts / OS /
  Scratch). `build/` itself is tracked — only `build/app/` and
  `build/installer/` (generated subtrees) are ignored, so icons and
  entitlements stay committed. Also ignored: `portal/_site/`,
  `portal/data/*.json`,
  `_logs/`, caches, `HANDOFF.md`/`AGENTS.md`/`research/` (local-only).
- README follows the org standard: theme-aware banner `<picture>`, shields
  badges, portal links, Installation + Development sections with commands
  that actually exist in `package.json`/`scripts/`.

## 19. Verification standard

A section is done when all of these are green (no in-repo test suite):

```bash
node scripts/check/typecheck.mjs        # both TS projects
node scripts/check/lint.mjs             # ESLint, warnings fail
node scripts/build/all.mjs --no-package # renderer + electron clean
node scripts/build/all.mjs --dry-run    # full nested plan, changes nothing
node scripts/dev/start.mjs              # dev loop boots
```

Packaging changes additionally require a full `npm run package` **on the
target OS** (each OS layout verified on its own host; CI matrix covers all
three when pushed). Every script entry point must honour `--dry-run`
without mutating.

- **CDP smoke grows with the app.** `scripts/check/cdp-smoke.mjs`
  (`npm run check:cdp`, local-only) boots the built app with an
  isolated data root and drives the renderer over CDP. Each landed
  page/service surface extends the scenario in the same chunk
  (service-bridge probes, page navigation, live-data rendering where
  the lane has network) — a page that exists but is never walked by
  the smoke is unverified. Before a release, also run it against the
  **packaged exe** (`--exe=`) so asar/fuse packaging is covered.
  The smoke logs launch→heading ms (§13 startup budget).
- **Tests and check scripts live in the project or the lab — never in
  a developer's scratch folder.** Any test/lane a project actually
  needs (`typecheck`, `lint`, CDP smoke, parser fixtures, release
  probes) is committed inside that project's repo
  (`scripts/check/…`) or in `helix-test-lab`. A fresh clone must be
  able to reproduce every verification claim from committed files
  alone: local-only scratch scripts may gather one-off evidence,
  but no gate, doc, or handoff may depend on them. (The CDP smoke
  is in-repo per app for exactly this reason; it needs a display
  and a prior build, both documented in its header.)
- **Real-Linux verification via xplat-lab.** Hosted runners are
  containers on shared kernels — sufficient for typecheck/lint, not
  ground truth for packaging or filesystem semantics. Where a lane
  needs a real kernel/ext4 (Linux `.deb`/AppImage builds, filename
  edge cases), run it in an **xplat-lab** VM (public org repo;
  fetchable checksum-verified Ubuntu/Debian images, QEMU by
  default, `node scripts/vm.mjs start|wait|run|stop` from any
  clone). Keep guests on-demand (boot → verify → stop); never
  commit images or instance state.
- **Scraper fixture lane.** Apps that parse third-party HTML keep
  gzipped captures of the live pages under `scripts/check/fixtures/`
  plus a manual lane (`scripts/check/parser-fixtures.mjs`) asserting
  the extracted shapes the app depends on. Recapture when the lane
  fails against a redesigned page — the failure is the point:
  markup drift must surface in the lane, not in the app. Not part of
  CI profiles (needs no network at run time; captures are committed).

## 20. Applying this to lz-launcher and r34v-player

Start from this base as-is. Deviations are expected and allowed — they do
not need permission from this document; they need a recorded reason in the
project's own `HANDOFF.md`/`ROADMAP.md`, and this guide should be updated
whenever a deviation proves itself the better default.

**Transfer wholesale:** repo layout (§2), platform layer (§4), IPC contract
model (§3), LocalStore/settings/cache/logging patterns (§5, §9, §12),
renderer shell/dock/pills/route-restore/overlay-window patterns (§6),
design tokens + appearance (§7), i18n setup (§8), `scripts/` kernel and
areas (§13), custom packager (§14), Setup shell + NSIS engine + launcher
installer (§15), portal (§16), GitHub automation + org secrets (§17),
root files/gitignore (§18), verification (§19).

**Replace per project:** domain services in `src/main/services/` (catalog
client, auth, downloads → launcher product/download services or player
media engine), shared domain modules in `src/shared/` (filter engine →
launcher/r34v domain rules; cdn → asset mirrors), page set (keep shell +
Settings/Library patterns; swap Reader for player/storefront surfaces),
installer detection keys/names/icons, portal copy.

**Keep the invariants:** `process.platform` only in `platform/`;
`VERSION` as source of truth; no hardcoded machine paths; secrets from org
secrets/env only; user data deleted only via an explicit toggle;
theme-aware images everywhere; no sibling-project references inside a repo.
