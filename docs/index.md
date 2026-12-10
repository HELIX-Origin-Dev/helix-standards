# HELIX Standards

Welcome to the documentation for **HELIX Standards**, the official **HELIX Origin** Antigravity plugin providing always-on engineering guardrails, cross-OS security baselines, non-blocking UI/worker architecture rules, Git/GitHub CLI discipline, and operational skills.

<p class="hx-badges">
  <a href="https://github.com/HELIX-Origin-Dev/helix-standards/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/HELIX-Origin-Dev/helix-standards/ci.yml?branch=main&amp;label=CI&amp;style=plastic&amp;labelColor=090b12" alt="CI" height="22" /></a>
  <a href="https://github.com/HELIX-Origin-Dev/helix-standards/actions/workflows/pages.yml"><img src="https://img.shields.io/github/actions/workflow/status/HELIX-Origin-Dev/helix-standards/pages.yml?branch=main&amp;label=Docs&amp;style=plastic&amp;labelColor=090b12" alt="Docs" height="22" /></a>
  <a href="https://github.com/HELIX-Origin-Dev/helix-standards"><img src="https://img.shields.io/badge/Plugin-Antigravity-818cf8?style=plastic&amp;labelColor=090b12" alt="Antigravity Plugin" height="22" /></a>
  <a href="https://github.com/HELIX-Origin-Dev/helix-standards/blob/main/LICENSE"><img src="https://img.shields.io/badge/License-MIT-38bdf8?style=plastic&amp;labelColor=090b12" alt="License: MIT" height="22" /></a>
</p>

## Architecture & Discovery

Antigravity discovers the plugin automatically once cloned or installed under the global plugins directory (`~/.gemini/config/plugins/helix-standards` or your configured `ANTIGRAVITY_PLUGINS_DIR`):

```mermaid
flowchart LR
    Repo["HELIX Standards Plugin Bundle"] --> Manifest["plugin.json (Name, Logo, Metadata)"]
    Repo --> AlwaysOn["rules/helix-standards.md (Always On)"]
    Repo --> OnDemand["skills/*/SKILL.md (Progressive Disclosure)"]
    AlwaysOn --> Guardrails["Execution, Per-OS Security & Git/gh Rules"]
    OnDemand --> Ops["git-gh-ops / helix-platform / release-notes / verify / research"]
```

## Quick Navigation

- **[Installation & Reinstall](getting-started/installation.md)** — Set up HELIX Standards on a new Windows, macOS, or Linux workstation using direct `git clone` or configurable installer scripts.
- **[Engineering & Security Standards](rules/global-standards.md)** — Full reference for always-on execution, UI threading, per-OS security, Git/GitHub CLI discipline, and branding standards.
- **[Skills Overview](skills/index.md)** — Reference for all 6 bundled on-demand Antigravity skills.
- **[Validation & GitHub Actions](contributing/validation-and-ci.md)** — Local schema/path-hygiene checks and automated CI/Pages/cleanup workflows.
