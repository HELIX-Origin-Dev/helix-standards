---
title: "Installation & Reinstall"
description: "HELIX Standards is designed for instant zero-friction setup whenever you provision or migrate to a new machine."
slug: "getting-started/installation"
category: "Getting Started"
weight: 1
---

HELIX Standards is designed for instant zero-friction setup whenever you provision or migrate to a new machine.

## Option 1: Direct Clone (Recommended for 1-Command Updates)

Clone the repository directly into your Antigravity plugins folder so updating later is a single `git pull`:

**Windows (PowerShell):**

```powershell
git clone https://github.com/HELIX-Origin-Dev/helix-standards.git "$env:USERPROFILE\.gemini\config\plugins\helix-standards"
```

**macOS / Linux:**

```bash
git clone https://github.com/HELIX-Origin-Dev/helix-standards.git "${HOME}/.gemini/config/plugins/helix-standards"
```

## Option 2: Clone Anywhere & Run Installer Scripts

If you keep source repositories in a separate workspace directory, run the bundled installer script to copy the plugin payload (or create a live directory junction / symlink during development):

**Windows (PowerShell):**

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\install.ps1
# Live-linked junction for active development + remove legacy migrated-settings folder:
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\install.ps1 -Link -CleanLegacy
```

**Windows (CMD):**

```bat
scripts\install.bat
```

**macOS / Linux:**

```bash
./scripts/install.sh
# Live symlink + remove legacy folder:
./scripts/install.sh --link --clean-legacy
```

> [!NOTE]
> Both `install.ps1` and `install.sh` check for directory junctions/symlinks safely before replacing an existing installation target, ensuring linked source repository contents are never deleted.

## Option 3: Other Agents (OpenCode, Claude Code, Codex, Cursor, Copilot)

Copy the matching distribution template from `templates/agents/` in this repo into your project's agent configuration location (see `templates/agents/README.md` for the exact target paths). The templates are short pointers to the canonical `rules/helix-standards.md`, so updates flow from this repo.

To browse everything interactively — rules, skills, agent integrations, templates, and docs — run the cross-platform TUI (PowerShell 7+ on Windows, Linux, and macOS):

```bash
pwsh -File tools/app.ps1          # or tools/Start-HelixStandardsTui.sh
pwsh -File tools/app.ps1 -List    # headless catalog
```

![HELIX Standards TUI — three-pane catalog browser](/assets/img/tui-preview.png)

See [The Standards TUI](/getting-started/tui/) for the full layout and keybindings.

## Configurable Path Options

Neither installer requires hardcoded machine paths. Override defaults with environment variables or CLI flags:

| Setting | Environment Variable | PowerShell Flag | Bash Flag | Default |
|---|---|---|---|---|
| Antigravity config root | `ANTIGRAVITY_CONFIG_DIR` | `-ConfigDir` | `--config-dir` | `%USERPROFILE%\.gemini\config` / `${HOME}/.gemini/config` |
| Plugins directory | `ANTIGRAVITY_PLUGINS_DIR` | `-PluginsDir` | `--plugins-dir` | `<ConfigDir>/plugins` |
| Plugin folder name | `HELIX_STANDARDS_PLUGIN_NAME` | `-PluginName` | `--plugin-name` | `helix-standards` |
| Full target install path | `HELIX_STANDARDS_TARGET_DIR` | `-TargetDir` | `--target` | `<PluginsDir>/<PluginName>` |

If an old `migrated-settings` folder exists from an earlier migration, pass `-CleanLegacy` (Windows) or `--clean-legacy` (macOS/Linux) to remove it cleanly.
