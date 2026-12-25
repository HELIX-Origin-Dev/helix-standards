<p align="center">
  <img src=".github/branding/banners/readme-banner-1280x320.png" alt="HELIX Standards Banner" width="100%" />
</p>

# HELIX Standards

<p>
  <a href="https://github.com/HELIX-Origin-Dev/HELIX-Standards/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/HELIX-Origin-Dev/HELIX-Standards/ci.yml?branch=main&amp;label=CI&amp;style=plastic&amp;labelColor=090b12" alt="CI" height="22" /></a>
  <a href="https://helix-standards.helix-origin.club/"><img src="https://img.shields.io/github/actions/workflow/status/HELIX-Origin-Dev/HELIX-Standards/pages.yml?branch=main&amp;label=Docs&amp;style=plastic&amp;labelColor=090b12" alt="Docs" height="22" /></a>
  <a href="https://github.com/HELIX-Origin-Dev/HELIX-Standards"><img src="https://img.shields.io/badge/Agents-All_Major_Agents-818cf8?style=plastic&amp;labelColor=090b12" alt="All major agents" height="22" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-38bdf8?style=plastic&amp;labelColor=090b12" alt="License: MIT" height="22" /></a>
</p>

**HELIX Origin's own internal agent standards** bundle for the org's coding agents (Antigravity, OpenCode, Claude Code, Codex, Cursor, Copilot) containing always-on global engineering rules, cross-OS security baselines, non-blocking UI/worker architecture standards, Git/GitHub CLI guardrails, repo automation templates, and operational skills — browsable via the cross-platform TUI in `tools/`. These standards are written for HELIX Origin's own projects and workflows and are primarily for org-internal use; the repo remains public under MIT, but it is **excluded from the org hub catalog** (`"exclude": true` in `.github/hub.json`) by design.

- **Documentation:** [helix-standards.helix-origin.club](https://helix-standards.helix-origin.club/)
- **HELIX Origin Portal:** [www.helix-origin.club](https://www.helix-origin.club/)

![HELIX Standards TUI — three-pane catalog browser](portal/assets/img/tui-preview.png)
## Quick Install

> The options below install the Antigravity plugin layout. For other agents (OpenCode, Claude Code, Codex, Cursor, Copilot), copy the matching template from [`templates/agents/`](templates/agents/README.md) instead — see [Agent Integrations & TUI Browser](#agent-integrations--tui-browser) below.

### Option 1: Direct Clone (1-Command Updates via `git pull`)

**Windows (CMD / PowerShell):**

```powershell
git clone https://github.com/HELIX-Origin-Dev/HELIX-Standards.git "$env:USERPROFILE\.gemini\config\plugins\helix-standards"
```

**macOS / Linux:**

```bash
git clone https://github.com/HELIX-Origin-Dev/HELIX-Standards.git "${HOME}/.gemini/config/plugins/helix-standards"
```

### Option 2: Clone Anywhere & Run the Installer Script

Clone the repository into any workspace directory, then run the cross-OS installer (supports copy mode or live junction/symlink mode):

**Windows (PowerShell):**

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\install.ps1
# Optional live-linked junction for development:
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\install.ps1 -Link -CleanLegacy
```

**Windows (CMD):**

```bat
scripts\install.bat
```

**macOS / Linux:**

```bash
./scripts/install.sh
# Optional symlink mode:
./scripts/install.sh --link --clean-legacy
```

## Configurable Paths

Both installers avoid hardcoded machine paths and honor environment variables and CLI overrides:

| Setting | Environment Variable | PowerShell Flag | Bash Flag | Default |
|---|---|---|---|---|
| Antigravity config root | `ANTIGRAVITY_CONFIG_DIR` | `-ConfigDir` | `--config-dir` | `%USERPROFILE%\.gemini\config` / `${HOME}/.gemini/config` |
| Plugins directory | `ANTIGRAVITY_PLUGINS_DIR` | `-PluginsDir` | `--plugins-dir` | `<ConfigDir>/plugins` |
| Plugin folder name | `HELIX_STANDARDS_PLUGIN_NAME` | `-PluginName` | `--plugin-name` | `helix-standards` |
| Full target install path | `HELIX_STANDARDS_TARGET_DIR` | `-TargetDir` | `--target` | `<PluginsDir>/<PluginName>` |

## Included Rules & Skills

| Type | Name | Purpose |
|---|---|---|
| Rule (`always_on`) | [helix-standards](rules/helix-standards.md) | Execution anti-loop discipline, per-OS security compliance, Git/GitHub CLI + branch-lifecycle rules, secret/agent-artifact hygiene, repo topics/root-files/automation standards, and HELIX branding |
| Skill | [git-gh-ops](skills/git-gh-ops/SKILL.md) | Cross-shell Git/GitHub CLI invocation, `.gitignore` hygiene, mutation approval protocol, verified `gh` JSON fields, and release publishing |
| Skill | [helix-platform](skills/helix-platform/SKILL.md) | GitHub Pages Actions deployments, `*.helix-origin.club` subdomains, portal docs sites, and `.github/hub.json`-authoritative org hub & Cloudflare health worker sync |
| Skill | [release](skills/release/SKILL.md) | Semantic release preparation guardrails |
| Skill | [release-notes](skills/release-notes/SKILL.md) | SemVer proposal & structured emoji release notes generation |
| Skill | [research](skills/research/SKILL.md) | Opt-in online research with local research log template |
| Skill | [verify](skills/verify/SKILL.md) | Proportionate local git/secret/check verification without looping |
| Skill | [electron](skills/electron/SKILL.md) | Electron-only mechanisms for remaining (legacy) Electron apps — IPC contract, platform layer, Modern-XP shell, packaging/installer, Electron verification lanes; builds on the primary Coding standards |
| Skill | [tauri](skills/tauri/SKILL.md) | Tauri-v2-only mechanisms for current Tauri desktop/mobile apps — native webview rules, config/per-OS merges, Rust platform modules, command/bridge contract, capabilities, plugin baseline, template SQLite store, Taurifier-native builds, per-OS packaging; builds on the primary Coding standards |

## Agent Integrations & TUI Browser

Standards ship for all major agents — Antigravity (plugin installers above), OpenCode and other `AGENTS.md` readers, Claude Code, Muse, and Cursor. Distribution templates live in [`templates/agents/`](templates/agents/README.md); copy the matching file into your project's agent configuration location. For OpenCode specifically, `templates/agents/opencode/install-opencode.ps1` (or `.sh`) wires a global installation: the universal `AGENTS.md` plus a live `instructions` entry for this checkout's rules, so every session loads the standards regardless of where it starts; a workspace `AGENTS.md` is wired separately into that workspace's local `.opencode/opencode.jsonc`, never the global config.

Browse everything interactively with the cross-platform TUI (PowerShell 7+ on Windows, Linux, and macOS; Windows PowerShell 5.1 also works):

```powershell
pwsh -File tools/app.ps1            # Windows: tools\app.cmd
pwsh -File tools/app.ps1 -List      # headless catalog
pwsh -File tools/app.ps1 -List -Json -Category agents
```

Linux/macOS launcher: `tools/app.sh` (requires `pwsh` on PATH).

## Project Structure

```text
helix-standards/
├── plugin.json                  # Antigravity plugin manifest (name, version, logo)
├── rules/helix-standards.md     # Always-on global rules (canonical source)
├── skills/                      # On-demand skills (electron, tauri, git-gh-ops, helix-platform, release, release-notes, research, verify)
├── templates/
│   ├── agents/                  # Per-agent distribution templates (AGENTS.md, CLAUDE.md, Copilot, Cursor)
│   ├── automation/              # Repo automation suite templates (labeler, stale, triage, Dependabot, CodeQL)
│   └── tests/                   # Modular PowerShell test harness/runner starters
├── tools/                       # Cross-platform standards TUI (app.ps1/.cmd/.sh)
├── scripts/                     # validate.mjs + cross-OS installers (install.ps1/.bat/.sh)
└── portal/                       # Obsidian-theme documentation site (source in portal/_docs/)
```

## Local Validation

```bash
node scripts/validate.mjs
```
