---
title: "Electron Standards — Packaging & Installer"
description: "Electron standards: no-electron-builder packaging and the custom Setup shell + NSIS engine."
slug: "electron/packaging-and-installer"
category: "Electron Standards"
weight: 5
---
> **Legacy scope:** these pages mirror `skills/electron/SKILL.md` for remaining Electron apps. Current apps are Tauri v2 template apps — see [Tauri App Standards](/skills/tauri/). Shared coding topics live in the primary Coding standards ([Global Standards](/rules/global-standards/)).

## 14. Packaging (no electron-builder)

Custom packager (`scripts/build/package.mjs`), deliberately without electron-builder (its tree pulls the `inflight`/`rimraf@2`/`glob@7` chain):

1. Stage `dist/` + `dist-electron/` + lockfile-resolved production
   dependency closure (resolved the way Node does, nested conflicts intact).
2. `@electron/asar` → `resources/app.asar`; copy Electron binary, rename.
   **Anything loaded by filesystem path must be asar-unpacked**: native `.node` addons (loader cannot dlopen from asar), spawned spawned helper binaries live outside asar entirely (staged into `resources/bin/` — see "Bundled external tools" below), and assets read by absolute path. Prefer an explicit post-asar copy into `app.asar.unpacked/` over glob patterns (unreliable over Windows paths). Verify in the packaged payload: the unpacked binary exists and actually launches/spawns from its unpacked path — presence in `node_modules` is not proof.
3. Stamp Windows exe icon + version info with pure-JS `resedit` (rcedit is
   archived/unmaintained). macOS: assemble `.app` (copy template `Resources` **and `Frameworks`**, rename executable, write `Info.plist` with bundle id + URL scheme, copy `icon.icns`).
4. Flip fuses with hardened defaults (`RunAsNode` off, cookie encryption
   on, env-var/inspect off, `OnlyLoadAppFromAsar` on, `GrantFileProtocolExtraPrivileges` **required true** — without it the renderer’s ES-module bundle is CORS-blocked over `file://`).
5. Per-OS distributables on the native host only (cross-packaging refused):
   macOS DMG via `hdiutil` (app + Applications symlink + background art); Linux `.deb` (`/opt/nh-reader`, desktop entry, hicolor icons, maintainer scripts) and portable `.tar.gz`.

**Bundled external tools** (the standard way to ship a native helper — 7-Zip in LZ Launcher; FFmpeg in r34v-player is the next candidate): pin the official upstream release set by version **and SHA-256**; the packager downloads it once into gitignored `build/tools-cache/`, verifies the hash (fail loud on mismatch), unpacks with a build-time tool only, and stages the executables into `resources/bin/` (`Contents/Resources/bin/` on macOS) — never inside asar, never downloaded at runtime by the app. Ship the upstream license file(s) plus a small `PROVENANCE.txt` (version, source URL, SHA-256) alongside the binaries. Runtime resolution order, where applicable: a capable already-installed tool may be probed first (e.g. LZ's extractor tiers: installed archiver → bundled set → OS handler), but the bundled set guarantees the capability with zero user setup. Build-time unpacker dependencies (e.g. `7zip-bin` used only to unpack the Windows 7-Zip installer) are `devDependencies` and must never ship or be spawned by the shipped app. Verify in the packaged payload that the staged binary launches (`<bin> --version`/`i` banner) from its real path.

Outputs: unpacked layout at `build/app/payload/`; distributables in `build/app/`. App version always from root `VERSION` (staged manifest, exe/bundle stamping).

## 15. Installer (custom Setup shell + embedded NSIS engine)

Architecture: an XP-fluid Electron wizard shell (`src/installer/`) drives a silent embedded NSIS engine; the whole payload is packed into **one portable signed exe** by a C# launcher stub.

- **Shell** (`main.cjs`/`preload.js`/plain renderer — no bundler, sandboxed preload is plain `.js`): top/bottom bars, full-height sidebar with committed generated art, content bevel; follows system light/dark. Detects existing installs from the registry — including legacy NSIS installs, whose uninstall key is reused for in-place updates under one entry. Detected installs get **Update / Repair / Uninstall** choices (license age-gate skipped); fresh installs walk license → destination → shortcuts. An explicit **remove-all-files-and-data toggle** is the only path that deletes user data; update/repair/uninstall preserve settings, library, and downloads. Shell copy is **standardized across installers**: identical wording everywhere, only the app name and versions substitute (welcome, detected-install notice, maintenance prompt); unknown detected versions read “unknown version”, never a raw `null`.
- **Engine** (`nsis/engine.nsi`): silent-always; custom params `/INSTALLDIR=`, `/DESKTOP=0|1`, `/UNINSTALLKEY=`, `/LOG=` (milestone lines the shell tails for progress). Copies files, writes shortcuts + uninstall entry (Start Menu shortcut always lives under `$SMPROGRAMS\${APP_PUBLISHER}\<App Name>.lnk`, where `APP_PUBLISHER` is passed from `package.json` `author`, i.e. `HELIX Origin`; upgrades clean up any legacy `$SMPROGRAMS\<App Name>` shortcut/folder). Its generated uninstaller removes only the install dir, the app's own shortcuts, and uses non-recursive `RMDir "$SMPROGRAMS\${APP_PUBLISHER}"` so sibling publisher shortcuts stay intact.
- **Single-file exe (split extraction + runtime cache):** a `csc`-compiled launcher (`src/installer/launcher/Launcher.cs`, assembly version from `VERSION`) embeds split resources (`embedded.zip` Electron runtime keyed by `runtimeStamp`, standalone `app.asar` installer UI keyed by `appStamp`, `engine.exe` NSIS engine keyed by `engineStamp`, and `stamp.txt`). It caches the Electron runtime under `%LOCALAPPDATA%\HELIX-Origin\<App> Setup\runtime-<runtimeStamp>\` (showing a minimal splash only when the runtime archive actually needs extracting — reused across releases on the same Electron version), refreshes the tiny `app.asar` in place, launches the Setup window immediately, and unpacks `engine.exe` via `--extract-engine` into `engines/<engineStamp>/` while the Welcome page displays a preparing-installation progress bar (gating `Next` until ready; silent `/S` waits automatically). Forwards all arguments (incl. silent `/S`, `/DIR=`) and propagates exit codes.
- **Build** (`scripts/build/installer.mjs`): guarded to run only after packaging and refuses stale payloads (app sources newer than `app.asar` → fail). Signs engine before embedding and final exe after compiling (`--sign`): org cert via `osslsigncode`, password via `-readpass` file only, never logged. Tool/cert resolution is env-first (`MAKENSIS`, `OSSLSIGNCODE`, `CSC`, `HELIX_CODESIGN_PFX`, `HELIX_CODESIGN_PASSWORD`) — never machine paths. The NSIS-generated uninstaller remains unsigned pending a signing-stub workflow.
- **NSIS plugins:** beneficial engine plugins are part of the standard and are adopted **org-wide in the shared engine**, never per-app divergently. Evaluation criteria: the plugin solves a real engine defect (not cosmetic), ships a maintained Unicode/x86-unicode build, and its license permits bundling. Currently adopted/endorsed:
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
  Plugin binaries are staged outside repos (machine-level tool dir); resolution at build time is env-only per the no-machine-paths rule (`LOCKEDLIST_PLUGIN_DIR` / `WINSHELL_PLUGIN_DIR` = the plugin's `x86-unicode` dir, or `NSIS_PLUGIN_DIR` = the tool-dir root, set in the dev-host environment) — no plugin DLLs are committed into app repos. Absent env (CI runners stage nothing) the engine compiles with every plugin call guarded out; an env var set but pointing at a missing DLL is a hard build error.
- **Assets:** sidebar/DMG art is committed generated output under `src/installer/renderer/assets/`; **all brand imagery is generated by the global branding kit generator, which lives outside every repo — there are no per-repo image-generation scripts at all.** Repos only copy in and consume the generator's committed outputs (icons likewise, under `build/icons/`; DMG backgrounds are the kit's `dmg/dmg-background-{dark,light}.png`, 540×380, copied into `src/installer/renderer/assets/`). The installer **sidebar base collage is shared across the org's adult-content apps** (identical graded dark/light variants of one base image; the per-app branding — logo, name, features — is HTML the Setup shell overlays at runtime, never baked into the image), chosen because it reads fittingly without being explicit.
