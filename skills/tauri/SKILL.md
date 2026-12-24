---
name: Tauri
description: HELIX Tauri v2 app standards — Tauri-specific mechanisms only (native webview rules, tauri.conf and per-OS config, Rust runtime and platform modules, command/bridge contract, capabilities and permissions, plugin baseline, template SQLite store, Taurifier-native builds, installer/Android/iOS packaging, and Tauri verification lanes). Builds on the primary Coding standards in rules/helix-standards.md, which govern every shared coding topic.
---

Use when building, packaging, releasing, or auditing a HELIX Tauri v2 app (Windows/macOS/Linux desktop, Android, iOS) — including Taurifier-template apps built with `--template <repo-root>`.

> Baseline extracted from the shipped Taurifier runtime (`app/src-tauri` canonical template) as proven by **LZ Launcher** (shipped standalone) and **NH Reader** (current template reference implementation). New Tauri apps start from the NH Reader-shaped template and replace only the domain frontend/bridge; LZ's standalone deviations are recorded there, not treated as defaults.
>
> **Layering (read first):** the primary **Coding standards** in `rules/helix-standards.md` govern every shared coding topic — purpose naming and naming collisions, modular structure, shared helpers/no duplication, pure-logic extraction, honest stubs, in-memory state with on-device SQLite cache and background work, startup budgets, error/logging discipline, comment style, scripts/tooling discipline, dependency/toolchain discipline, configuration/paths/secrets handling, and verification economy. This skill builds on them and contains **only Tauri-v2-specific rules and mechanisms**; it never restates them. Where a topic here overlaps a coding standard, the coding standard wins and this skill just adds the Tauri mechanism. If a rule you are about to write here would make sense in Electron, plain Rust, or plain React, it belongs in the Coding standards (or the Electron skill) instead.
>
> **Read the Tauri v2 documentation fully before relying on any Tauri feature** (config schema, capabilities ACL, plugin APIs, mobile builds). Never code against remembered v1 APIs or guessed v2 surfaces — local evidence and the official docs/source win over habit.

## 1. Principles (Tauri-specific only)

- **Native webview, stock platform user agent — always.** The site/app loads natively in the platform webview (WebView2 / WKWebView / WebKitGTK) with its stock UA. No hidden-browser navigation or extraction as a data path, no DevTools-protocol/CDP attachment or screencast driving, no driving the user's system browser, no cookie extraction from system browsers, and **no UA spoofing** (overriding the native UA breaks site trust checks; `--user-agent` was removed from the template for this reason). Legitimate fetching/parsing only: plugin-http API calls from the bridge, or the site's own pages rendered in the webview.
- **Own-site UI runs on Taurifier native methods.** Template apps with a custom frontend (built via `--template <repo-root>`) use the template runtime's native methods (store commands, window/navigation/tray hooks, plugin APIs) behind the app bridge. The builder enforces the runtime-wiring markers; a custom frontend that bypasses the template runtime to re-implement native behavior is a defect.
- **No child windows for downloads.** Download resolution is programmatic (API/bridge calls, host-specific resolvers in code). Child webview windows exist only where a flow genuinely needs the real page (e.g. an in-app login page that must solve a browser challenge in the real page and pass credentials back once authorized).
- **External URLs stay in-app by default.** Apps that wrap or mirror a target site never hand external URLs to the system browser implicitly: internal-URL scoping and blocked-external-URL handling are template behaviors (`--internal-urls` / `--block-external-urls` class options), and any system-browser handoff is an explicit, narrow, app-owned decision — recorded in the app's own docs, never a template default.

## 2. Repository layout

```
src/                          React frontend (Vite root)
├── bridge/                   the ONLY frontend→Tauri surface (invoke wrappers, types)
├── renderer/                 pages/components/app helpers/styles (Electron-free, DOM-only)
└── shared/                   cross-process types/contracts (no DOM, no Tauri imports)

src-tauri/
├── Cargo.toml                app_lib crate; tauri v2 + plugin deps; per-target cfg deps
├── build.rs                  tauri_build::build() only
├── tauri.conf.json           base config (merged under by Tauri.<os>.toml)
├── Tauri.windows.toml        Windows bundle overrides (arrays replace wholesale)
├── Tauri.macos.toml          macOS bundle overrides
├── Tauri.linux.toml          Linux bundle overrides
├── Tauri.android.toml        Android bundle overrides (minSdkVersion, icons)
├── Tauri.ios.toml            iOS bundle overrides
├── capabilities/
│   └── default.json          window-scoped ACL grants (§6)
├── icons/
│   ├── source.png            official master icon (only input to generation)
│   └── …                     standard `tauri icon` output set
├── nsis/
│   └── installer.nsi         custom NSIS template (when present, §10)
└── src/
    ├── main.rs               thin binary entry → lib::run()
    ├── lib.rs                composition root: builder, plugins, State, invoke_handler
    ├── options.rs            generated-option types + parsing (template)
    ├── navigation.rs         navigation/window-open policy (template)
    ├── window.rs             window creation/geometry (template)
    ├── tray.rs / menu.rs     tray + menu (template)
    ├── store.rs              SQLite worker + cache_*/secure_* commands (template, §8)
    ├── generated_inject.rs   BUILDER-GENERATED — never hand-edit
    └── platform/
        ├── mod.rs            cfg dispatch + no-op fallbacks for other OSes
        ├── windows.rs        cfg(target_os = "windows") only
        ├── macos.rs          cfg(target_os = "macos") only
        ├── linux.rs          cfg(target_os = "linux") only
        ├── android.rs        cfg(target_os = "android") when mobile is enabled
        └── ios.rs            cfg(target_os = "ios") — module exists from day one (§4)
```

`taurifier-options.json` beside `src/` is builder-generated per app (all ported CLI options) — never hand-edit it or `generated_inject.rs`; regeneration happens on every Taurifier build.

## 3. Configuration (`tauri.conf.json` + per-OS merges)

- **Base config** (`tauri.conf.json`): `identifier` is the app's reverse-DNS id and never changes after release; `version` mirrors the single version source mechanically (Coding standards configuration rule — the Tauri mechanism is that `tauri.conf.json`, `Cargo.toml`, `package.json`, and `VERSION` are kept in lockstep per release); `productName` is the formal display name.
- **Merge rule:** `Tauri.<os>.toml` files merge over the base config, and **arrays replace wholesale** — any per-OS file that sets `bundle.targets` or `bundle.icon` repeats the full array. This requires the `config-toml` feature on both `tauri-build` and `tauri` in `Cargo.toml`; without it the per-OS files are silently ignored.
- **Frontend wiring:** `build.frontendDist` points at the built `dist`, `build.devUrl` matches the Vite dev port (1420 in the template), `beforeDevCommand` runs the dev server, and `beforeBuildCommand` points at the repo's hash-gated frontend wrapper (`scripts/build-frontend.mjs`, stamp `dist/.frontend-hash`, force with `NH_FRONTEND_FORCE=1`-style env) — never a bare `npm run build`. The gate makes repeat local builds and CI legs that restore a stamped `dist` skip the Vite rebuild entirely; the builder copies `dist` through template workspaces (it is deliberately not in the exclusion set) so the skip fires in-workspace too.
- **Windows:** `app.windows` is normally empty in template apps (windows are created programmatically in Rust — declarative windows are for trivial shells only); `bundle.windows.webviewInstallMode.type` is `embedBootstrapper`; `bundle.windows.nsis.installMode` is `currentUser`; a custom NSIS template is wired via `bundle.windows.nsis.template` + `installerIcon`/`uninstallerIcon` (§10).
- **Windows signing (per-platform security requirement):** release builds MUST sign the inner app exe during bundling — `bundle.windows.certificateThumbprint` + `timestampUrl` (RFC 3161) + `digestAlgorithm: "sha256"` supplied via a CI-generated Tauri merge config (builder `--config` consolidated build file; the thumbprint comes from the org codesigning secret, never a literal in the repo), with the PFX imported into the runner cert store for the build. Post-build outer signing alone (osslsigncode on the installer) is the fallback only when no thumbprint secret is configured. Release legs verify the shipped setup's Authenticode signer thumbprint against the secret. PE version metadata is part of signing hygiene: `bundle.publisher` (CompanyName), `bundle.copyright` (LegalCopyright), and purpose-written `bundle.shortDescription`/`longDescription` must be set (upstream derives FileDescription from productName since tauri-build rc.11 — the descriptions still complete the bundle metadata), and the Tauri-generated application manifest stays enabled — metadata-empty binaries draw Defender static-analysis flags even when signed. A self-signed dev certificate satisfies the mechanics but NOT trust: its chain terminates in an untrusted root, so SmartScreen/Defender will flag installers until a trusted OV/EV code-signing certificate is adopted org-wide — record that state honestly in release notes/issues instead of claiming signed = trusted.
- **macOS:** `bundle.macOS.minimumSystemVersion` is `"15.0"` (the org floor — "16" does not exist) and `signingIdentity` is `"-"` (ad-hoc signing is the org adoption; there is no org-wide paid signing identity). Entitlements stay minimal per the per-OS security bullet in the rules.
- **Android:** packages come from `tauri android build` (`--apk` / `--aab`), not `bundle.targets`; the per-OS toml carries the mipmap icon set and `[bundle.android] minSdkVersion = 24`. The generated Android project is patched by a committed repo script (`scripts/android/patch-manifest.mjs`) that keeps manifest permissions minimal (INTERNET-only baseline; each added permission is individually justified in that script).
- **iOS:** unsigned/ad-hoc only (no provisioning secrets org-wide): `tauri ios build --target aarch64 --no-sign` on a macOS runner produces `.app` bundles that are Payload-zipped into an `.ipa` resignable by AltStore/SideStore-class tooling. iOS is built in CI (macos-15 + Xcode); it cannot be compiled on Windows/Linux dev hosts.
- **CSP:** `app.security.csp` is set deliberately per app type and the choice is documented in the app — template shells that render remote wrapped content ship `csp: null` because the remote origin owns its policy; own-site-UI apps (NH Reader class) set a real CSP for bundled content. Never copy another app's value blindly.
- **Global Tauri:** `app.withGlobalTauri: true` in template apps (the frontend uses the global `window.__TAURI__` surface through the bridge only — renderer code never touches globals directly, §5).

## 4. Rust runtime structure

- `main.rs` is a thin entry calling `lib::run()`; all wiring lives in `lib.rs` (builder, plugin registration, `manage()`d State, `.invoke_handler(tauri::generate_handler![…])` with every command listed in the one registry).
- Shared/template logic lives in `options` / `navigation` / `window` / `tray` / `menu` / `store`; **OS-specific behavior lives only in the cfg-gated `platform/` modules** — shared code never branches on `cfg(target_os)` inline. `platform/mod.rs` dispatches with `#[cfg(...)]` arms and provides no-op/identity fallbacks for OSes without an implementation, so mobile targets still compile before their module is filled in. Mobile support exists from the first commit (stub fallbacks are fine; absence is not — mobile compile breaks late otherwise): Android and iOS share one `mobile` module while their hooks are identical, splitting into per-OS modules only when their behavior actually diverges (user, 2026-12-23).
- Per-OS native dependencies are Cargo target dependencies (`[target.'cfg(target_os = "windows")'.dependencies]` — e.g. `winreg`, `windows` with only the features actually read, such as `UI_ViewManagement` for accent/theme reads). Never add a platform-only crate as an unconditional dependency.
- Template startup hooks run before Tauri resolves paths where they must (portable-mode data-dir redirection, process-env application) — the mechanism is `apply_startup_env` called first in `run()`; app-specific pre-builder hooks follow the same placement, never scattered `set_var` calls.
- **Icons** are generated only by the standard `tauri icon` pipeline from `src-tauri/icons/source.png`, which is the official site/product source icon (official favicon/artwork as-is). Never custom-drawn, AI-generated, or backup-build icons; cropping/scaling of the official master is the only permitted preparation.

## 5. Commands & the frontend bridge

- Rust commands are `#[tauri::command]` async fns returning `Result<T, String>` (or a typed error serialized to the frontend), registered once in `generate_handler!`. Command names are purpose-named verbs in snake_case (`system_colors`, `cache_put`, `secure_get`, `fs_allow_dir`); renaming a command updates the bridge in the same pass.
- **The bridge is the only invoke surface.** `src/bridge/` wraps every `invoke()` and plugin call exactly once with typed request/reply shapes; renderer/pages/components never call `invoke`, `__TAURI__`, or plugin APIs directly. Bridge wrappers degrade honestly on failure (expected-absence reads return `null`/defaults; real failures surface), and swallowing is confined to the bridge's documented fallback points (see the Coding standards error rule for the discipline).
- Long-running Rust work runs off the async runtime's blocking path: dedicated worker threads with channel-owned state (§8) or `spawn_blocking` for synchronous waits — command handlers never block the async runtime on disk/CPU (the background-work rule's Tauri mechanism).
- State that commands need is `manage()`d once at builder time (store worker, app dirs); commands take `State<'_, T>` — never globals/statics for app state.

## 6. Capabilities & permissions (Tauri v2 ACL)

- Permissions live in `capabilities/*.json`, scoped to named windows (`windows: ["main"]`). **Remote/wrapped-site content receives no Tauri IPC capabilities** — the local shell page is the only capability holder in template apps (the canonical `default.json` description states this; keep it true).
- Grant the minimum per plugin surface, individually (`core:window:allow-set-size`, not `core:window:default` wholesale where avoidable): each `allow-*` grant, each `fs:scope` path, each `http:default` host pattern, and each opener URL/path pattern is a deliberate line. `http` allowlists are per-scheme+host (`https://site.example/**`, `https://*.site.example/**`) — never `http://*`/`https://*` for the http plugin. Opener grants are the one place broad URL patterns appear, and only in apps whose product explicitly hands URLs out.
- Filesystem scope is path-anchored (`$HOME`, `$APPDATA`, `$APPLOCALDATA`, `$DOWNLOAD` + `/**/*` children). User-chosen directories outside the scope are added at runtime through the template's own command (`fs_allow_dir`) from an explicit user dialog pick — never by widening the static scope to a drive root.
- A permission may only be granted for a plugin/feature actually compiled in (§7); a capability referencing an uncompiled plugin fails the build — treat that as the audit working, not as noise to silence by adding features.

## 7. Plugin baseline

Org Tauri apps compile the Taurifier plugin set (all Tauri v2): `opener`, `single-instance`, `global-shortcut`, `sql` (feature `sqlite`), `dialog`, `fs`, `http` (feature `unsafe-headers` only where header control is genuinely required), `notification`, `clipboard-manager`, `window-state`, `deep-link`, `autostart`, `updater`, plus template crates. Tauri crate features are minimal and intentional: `tray-icon` and `image-png` only when tray/icon work exists, `devtools` only behind the template's documented need, `config-toml` when per-OS tomls ship (§3). The adblock engine ships as the org crate `taurifier-adblock` (path dependency in template apps; the builder copies it into the workspace) — apps never vendor a divergent fork. Single-instance is always on (second launches forward args/deep links to the running instance); isolated test/data-root profiles bypass the lock through the template's documented mechanism, never by removing the plugin.

## 8. Template SQLite store (persistence mechanism)

The Coding standards own the state/persistence rule; the Tauri template mechanism: `store.rs` runs one dedicated worker thread that exclusively owns the SQLite connection (tables `cache` for app data, `secure` for auth/session secrets, in the OS app-data dir). Commands (`cache_get/put/delete`, `secure_get/set/delete`, …) are async and resolve over an `mpsc` channel with a one-shot-style reply awaited via `spawn_blocking`, so disk I/O can never block the UI or async runtime. The frontend keeps the authoritative in-memory copy and hydrates/mutates through these commands; the bridge serializes writes. App-specific persisted state uses new tables/keys through the same worker — never a second SQLite connection from the webview or a plugin-sql side channel competing with the worker.

## 9. Frontend integration

- Vite serves the React root; production loads from `frontendDist` over the Tauri asset protocol (`base: './'` semantics come from the Vite config, §3 wiring). Dev parity: `beforeDevCommand` + `devUrl` port must agree.
- System-derived appearance on Tauri: native reads happen in Rust behind commands (e.g. `system_colors` reading WinRT `UISettings` accent/background/foreground on Windows; registry `AccentColor` is the decoded fallback — ABGR, not ARGB) and reach CSS as custom properties that the bridge applies; CSS system keywords (`Canvas`, `AccentColor`, …) cover what the platform exposes natively (mobile). Per-platform palette hexes/font stacks in frontend code are banned by the org UI standard — the Tauri mechanism only supplies the runtime values.
- Dev-only self-verification, where an app ships it (NH Reader pattern), is compiled out of production: a marker-file trigger in the real app-data dir driving the real router/resize/page APIs and writing JSON results there for readback. It never uses CDP/driving and never ships enabled.

## 10. Build, packaging & installers

- **Taurifier-native path (preferred for template apps):** the repo's `scripts/build-app.mjs` resolves the local `@helix-origin-dev/taurifier` devDependency first (global CLI fallback), forwards platform/bundle flags (`-p/-a/--bundle-targets`) to the builder, and collects artifacts from the builder OUT layout (desktop `bundle/<kind>/`, Android apk/aab, iOS `.app` bundles → Payload-zip IPA in workflows). The builder stages the template into a temp workspace, installs frontend deps (npm-cached), generates icons, builds with the bundled Tauri CLI, and copies artifacts out — one build at a time, never concurrent with a dev server on the same tree. Installers are opt-in: without an explicit `--bundle-targets` the builder produces only the loose app binary (`--no-bundle`) so local output stays directly debuggable; self-contained installer wrappers are built only when requested (release legs pass `--bundle-targets`). App binaries always land under `src-tauri/target/release/**` (debug: `target/debug/**`) — the builder sets `CARGO_TARGET_DIR` to `<app>/src-tauri/target` (user template tree, or the generated workspace for wraps). Never redirect via `.cargo/config.toml`: a config-level `target-dir` also hijacks standalone mobile builds, where Tauri's CLI computes the Rust library path under the standard layout and archives fail with "Library not found" (NH iOS/Android, lab-verified); the redirect lives only in the builder env for builder-driven desktop builds. The release dir is assembled as the proper app tree in place: exe + loader DLLs + `resources/frontend` loose internals (served at runtime via the `app://` protocol from `resource_dir()`), and the builder OUT mirrors that tree. No portable self-contained exe is ever the product, and no new root folders are created outside `target/` (already gitignored); installers (with their Portable mode) are built from those same binaries.
- **Standalone path:** shipped standalone apps (LZ Launcher) build with `tauri build` directly from `src-tauri`; treat the two paths as equivalent only where both are proven — a repo migrates explicitly and records the deviation.
- **NSIS:** custom templates live at `src-tauri/nsis/installer.nsi` wired from `tauri.conf.json`, using the **stock NSIS/MUI color scheme** with no custom theming hooks (system-derived installer palettes and dark-mode Explorer theming were tried in NH and dropped 2026-12-23 — they fought MUI theming into black-on-black pages). Once all four apps are finished, the proven NH script is promoted into Taurifier's bundled default template and consuming apps drop their per-app overrides. Installer verification is zero-mutation: `HELIX_INSTALL_DRYRUN=1` / `scripts/build/installer.mjs --dry-run` only — never complete a real install/uninstall on a dev machine.
- Bundled native helpers (archivers, media tools) ship as bundle resources staged outside asar-equivalents (bundle `resources`), resolved at runtime env/PATH-first with the bundled copy as floor; version+SHA-256 pinning is in the Coding standards dependency rule.
- Release legs build once each from the stamped `dist` (§3) and must not re-run typecheck/frontend-build per leg — verification happens once in the publish job (org validation economy, rules automation section).

## 11. Verification (Tauri lanes)

Verification economy and real-usage proof are in the Coding standards; the Tauri lanes:

- `node scripts/check/typecheck.mjs` + frontend build (hash-gated wrapper) once per input change; Rust changes run `cargo check`/`cargo build` job-limited (`-j 1`) — never unattended on small dev hosts.
- A Tauri claim is proven on the **launched binary with real window interaction**, never by CDP attachment/driving (bot-flagged and prohibited for Taurifier-built apps) and never by calling commands directly as a substitute for UI behavior. Agent launches of app windows require explicit user consent per launch; otherwise verification is build/typecheck/programmatic only and the user launches.
- Packaging proof is per-OS on its native host/runner (cross-packaging refused): desktop bundles, Android APK/AAB (`tauri android build` + manifest-patch script applied), iOS unsigned IPA path in CI. macOS/iOS compile correctness is CI-proven (no macOS dev host org-wide); a green Windows build says nothing about the macOS leg.
- Installer/NSIS changes verify by dry-run (§10) plus a makensis compile in the Tauri build; visual checks are user-screenshot passes per page (welcome/maintenance/directory/start-menu/instfiles/finish), in both system modes.

## 12. Applying this to current and new apps

- **NH Reader** is the current reference implementation (template shape, hash-gated frontend, bridge/store, capabilities, per-OS tomls, NSIS stock-scheme template). New Tauri rebuilds (R34V Player, R34G Player) copy its mechanisms and replace only domain bridge/frontend.
- **LZ Launcher** is the shipped standalone proof (custom NSIS maintenance template, ad-hoc macOS signing, embedded WebView2 bootstrapper, per-user NSIS); its standalone build path is a recorded deviation until it migrates to the Taurifier-native path in its carry-back phase.
- **New Tauri app checklist:** identifier + name collision check (Coding standards) → template layout (§2) → per-OS modules incl. iOS stub (§4) → bridge-first frontend (§5) → minimal capabilities (§6) → plugin baseline (§7) → store-backed state (§8) → Taurifier-native build wiring (§10) → Tauri verification lanes (§11).
