---
title: "Electron Standards — Shell, UI & Modern-XP Styling"
description: "Electron standards: renderer shell, Modern-XP palette, styling and appearance (§§6–7)."
slug: "electron/shell-and-styling"
category: "Electron Standards"
weight: 3
---
> **Legacy scope:** these pages mirror `skills/electron/SKILL.md` for remaining Electron apps. Current apps are Tauri v2 template apps — see [Tauri App Standards](/skills/tauri/). Shared coding topics live in the primary Coding standards ([Global Standards](/rules/global-standards/)).

## 6. Renderer shell & UI

**Shell** (`App.tsx`): frameless-feeling top bar + icon-only bottom dock (Dashboard / Discover / Search / Library / Settings; titles in tooltips/`aria-label`s only — visible text labels on dock buttons clutter the dock and are not used), Back button with per-route state restoration, search as a dock destination page (never a titlebar form; deep-link/`#code` pasting lives in that page's search field), per-OS window controls, PIN lock overlay, error boundary, full-bleed reader.

**Dock: one sanctioned shape.** The full-width **bottom bar** as built for LZ Launcher is the org-wide standard — its style and size are normative (reference implementation: lz-launcher's app shell): fixed stripe spanning the window width, border-top, icon-only buttons with tooltips/`aria-label`s and count badges, in-flow (content never scrolls underneath). Normative metrics (LZ values): **53px total height** — 1px border-top + 8px vertical padding + 36px-tall buttons (44px wide, 20px icons), 8px gaps. The floating pill dock is retired; every app aligns to the bottom bar at these dimensions. Consistency across apps is the point — one chrome, everywhere.

**Standardize everything shareable.** The dock is one instance of the general rule: frame and titlebar (drag regions, caption-button size/style), window border, default/minimum window size and geometry clamping, maximize/restore handling, and any other shell behavior that can be shared across apps **is** a standardized feature with normative values in this document — implemented identically in every app, never per-app improvisation. When an app needs a deviation, the standard changes first, then all apps. Normative shell metrics (LZ reference values, identical everywhere): titlebar height **44px** (`$titlebar-height` token, zero vertical padding — content centered), custom caption/window-control buttons **38×28px**, brand mark 22px, window defaults 1280×840 clamped to the work area via the shared `clampWindowGeometry`.

**The titlebar stays minimal.** It carries only the brand, Back, and window controls (plus transient status that needs at-a-glance visibility, e.g. a Cloudflare-challenge warning). Everything else gets a proper home instead of titlebar furniture: search lives on the catalog/browse page that consumes it, profile/account is its own destination, and feature toggles (SFW blur, queue, filters) live on the pages/settings that own them. LZ Launcher is the reference: no search box, profile, or toggles in its titlebar — each feature sits on the page where it belongs. Siblings align; a crowded titlebar is a defect, not a convenience.

**Navigation model** (`app/route.ts` + `useRoute.ts` + `scrollMemory.ts`): route is a typed value, not a URL string; the history stack preserves per-route UI state (scroll position, filters, page) so Back from Gallery/Reader returns exactly where the user was.

**Visual language: modern-XP (the installer is the reference).** All surfaces — apps and Setup installers alike — share the modern-XP design language: a contemporary modification of classic XP (Luna) bevels and gradients, softened and mixed with flat plastic tones. The full locked palette is specified in §7 (Modern-XP palette) — tokens, sunken bevel system, gloss blends, radii, and fonts are normative and identical across apps and installers; the installer rendition is the reference implementation and apps mirror it element-for-element (a partial application is a defect: this design only reads correctly at 100% coverage). Changes to the language land in the shared tokens/styles of every app and installer in the same pass.

**Title-bar status pills (retired as a pattern):** the crowded topbar of status pills (SFW blur toggle, download-queue, blacklist count, AdShield state, account button) is superseded by the minimal titlebar rule above — those affordances move to their owning pages (Settings sections, Library downloads tab, Profile destination). Only genuinely transient warnings (e.g. Cloudflare challenge) may surface in the titlebar, and they link to the owning surface rather than duplicating its controls.

**Pages:**

- **Dashboard** — stat cards (favourites, collections, history, downloads with size, AdShield blocks, cache size) + Continue Reading, active/recent downloads, recent favourites panels; purpose-sized with designed empty states. Random quick-action button.

**Design patterns are standards; expressions stay per-app.** Patterns like the feature-rich dashboard (stat cards, continue/recent rails, active downloads, quick actions, designed empty states) are shared org-wide — but each app applies them uniquely to its own service and data: LZ Launcher's dashboard is the reference example of the pattern done completely, yet NH Reader's and R34V Player's dashboards are their own. Standardize the pattern and its quality bar, never clone another app's content. This holds for **every dock-hosted page** (Discover/Browse, Library, Downloads, Settings, Profile, …): each page type has a shared design pattern — purpose, layout density, filter/toolbar placement, card/grid treatment, empty states — and each app designs its instance of that page uniquely around its own service. Same skeleton of quality, different flesh per app.
- **Discover** — Popular pinned to one row of five (no pagination); Latest shows two rows of seven, backfilled from following server pages so filtering never leaves ragged rows.
- **Browse** — full catalog browsing, fixed seven-across × three rows, targets exactly 21 visible items via backfill (`feedPaging.ts`).
- **Gallery** — cover/pages preview grid (expandable), local + account favourite toggles, collections picker with inline create-and-add, related galleries, explicit CBZ/Folder download buttons with live status, continue-at-page labels from reading history.
- **Reader** — full-bleed; modes/fit/webtoon paging (`readerPaging.ts`), keyboard-driven HUD, scrubber.
- **Library** — one destination, internal tabs: local favourites, account favourites, history (resume at page), collections (open/remove/move/ export/import), downloads (live per-page progress). No separate routes.
- **Settings** — Appearance (dark/light/system), Filters and Blacklist sections hosting the child windows, Privacy (deep links, boss key, SFW blur), Download queue presets, account sync, Debug log toggle.
- **Filters / Blacklist** — not routes: overlay windows hosted from Settings (`FiltersWindow`/`BlacklistWindow` components over `FiltersPage` content). Tag chips cycle **off → filter → block → off** (`TagChipState` in shared code); blacklisted tags are greyed out and unselectable as filters until removed from the blacklist section.
- **DownloadQueueDrawer** — live jobs with progress/speed, retry countdowns, clear-finished, queue presets; opened from the title-bar pill.

**Components:** `MirrorImage` (mirror fallthrough on failed loads), `GalleryCard`, `WindowControls`, `PinLock`, `BossScreen`, `ErrorBoundary`, `TagBrowser` (by-type tag/artist/character browsing with type pills), `formAtoms`.

**Pure helpers** (`renderer/app/`): keep renderer logic Electron-free and exported from small modules — route model, scroll memory, feed paging, reader paging, gallery meta, tag query, account sync, random pick (explicit press only, filter/blacklist-respecting retry past blocked draws), byte formatting, window-control layout. Random is an **action**, never a page.

**Backfilled feeds pattern:** when filtering is client-side, keep fetching server pages until the visible-row target is met, so fixed grids never show short rows. Page-count bounds and language/tag rules are enforced client-side regardless of server hints.

## 7. Styling & appearance

- Design tokens live **only** in `renderer/styles/_tokens.scss`; nothing outside that file hard-codes a colour (fallbacks in `var(--x, #hex)` are acceptable). `global.scss` + per-page `*.module.scss` (Modular SCSS).
- Appearance is persisted (`colorScheme: 'dark' | 'light' | 'system'`) and applied via CSS custom properties; system follows `prefers-color-scheme`.
- **Modern-XP palette (locked, identical in every app + installer):** classic-XP bevel/gradient anatomy softened with modern styling and flat plastic (matte) tones. The design only reads at 100% element coverage — panels, buttons, bars, inputs, progress, chips, badges, captions, dock keys all carry it; a leftover flat element is a defect.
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
- Icons are real sized SVGs (Lucide) in-app; window/taskbar/exe surfaces use correctly-sized PNGs/ICO from the branding kit (packed ICOs render inconsistently in-app — ICO is for shortcuts/exe only).
- **Every Markdown/portal image is theme-aware** (`<picture>` with dark/light `source` elements) — no lone single-variant images anywhere in the repo. Badges (dynamic shields.io SVG) are the only exception.
