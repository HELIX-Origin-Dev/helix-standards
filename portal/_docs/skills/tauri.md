---
title: "Tauri App Standards (`tauri`)"
description: "HELIX Tauri v2 app standards: native webview rules, config and per-OS merges, Rust platform modules, command/bridge contract, capabilities, plugin baseline, template SQLite store, Taurifier-native builds, and per-OS packaging."
slug: "skills/tauri"
category: "Skills Reference"
weight: 7
---

Load the `tauri` skill when building, packaging, releasing, or auditing a HELIX Tauri v2 app (Windows/macOS/Linux desktop, Android, iOS), including Taurifier-template apps built with `--template <repo-root>`. It builds on the primary **Coding standards** (`rules/helix-standards.md`), which govern every shared coding topic; the skill itself contains only Tauri-specific mechanisms.

## What it covers

- **Native webview rule:** stock platform UA in WebView2/WKWebView/WebKitGTK; no CDP attachment/driving, no UA spoofing, no system-browser cookie extraction; own-site UI on Taurifier native methods behind the app bridge; downloads resolved programmatically, never via child windows.
- **Configuration:** `tauri.conf.json` merged under by per-OS `Tauri.<os>.toml` files (arrays replace wholesale; requires the `config-toml` features), hash-gated `beforeBuildCommand`, Windows `embedBootstrapper` + currentUser NSIS, macOS 15.0 floor with ad-hoc signing, Android `tauri android build` packages with a committed manifest-patch script, and unsigned/ad-hoc iOS IPAs.
- **Rust runtime:** thin `main.rs`, composition-root `lib.rs`, shared template modules, and cfg-gated `platform/{windows,macos,linux,android,ios}` modules with no-op fallbacks (the iOS module exists from day one); per-OS Cargo target dependencies only.
- **Commands & bridge:** one `generate_handler!` registry of purpose-named async commands; `src/bridge/` is the only frontend→Tauri surface; worker-thread/`spawn_blocking` execution so commands never block the runtime.
- **Capabilities & plugins:** window-scoped least-privilege ACL grants (remote content gets no IPC), path-anchored fs scope extended at runtime only for user-picked dirs, per-host http allowlists, and the org Tauri v2 plugin baseline with minimal features.
- **Template store:** the dedicated SQLite worker thread (`cache_*`/`secure_*` commands) as the persistence mechanism behind in-memory authoritative frontend state.
- **Builds & verification:** Taurifier-native `scripts/build-app.mjs --template` path with builder OUT artifact layout, custom NSIS template with zero-mutation dry-run verification, and Tauri verification lanes (job-limited cargo, launched-binary real-usage proof — never CDP — and per-OS native-host packaging proof).
