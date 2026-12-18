---
title: "HELIX Standards Documentation"
description: "Documentation for the HELIX Standards Antigravity plugin — global engineering rules, per-OS security compliance, Git/GitHub CLI guardrails, and operational skills."
permalink: /
layout: docs
book: docs
modal: false
hero:
  eyebrow: HELIX Origin • Documentation
  title: "HELIX Standards"
  lead: "Welcome to the documentation for HELIX Standards, the official HELIX Origin standards bundle for all major coding agents (Antigravity, OpenCode, Claude Code, Codex, Cursor, Copilot) providing always-on engineering guardrails, cross-OS"
  actions:
    - label: "Installation & Reinstall"
      url: /getting-started/installation/
      style: primary
    - label: GitHub Repository
      url: https://github.com/HELIX-Origin-Dev/helix-standards
---

Welcome to the documentation for **HELIX Standards**, **HELIX Origin's own internal agent standards** bundle for the org's coding agents (Antigravity, OpenCode, Claude Code, Codex, Cursor, Copilot) providing always-on engineering guardrails, cross-OS security baselines, non-blocking UI/worker architecture rules, Git/GitHub CLI discipline, repo automation templates, and operational skills — browsable via the cross-platform standards TUI (`tools/app.ps1`). These standards are written for HELIX Origin's own projects and workflows and are primarily for org-internal use; this site is the repo's own documentation surface and the project is **excluded from the org hub catalog** by design.

<p class="hx-badges">
  <a href="https://github.com/HELIX-Origin-Dev/helix-standards/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/HELIX-Origin-Dev/helix-standards/ci.yml?branch=main&amp;label=CI&amp;style=plastic&amp;labelColor=090b12" alt="CI" height="22" /></a>
  <a href="https://github.com/HELIX-Origin-Dev/helix-standards/actions/workflows/pages.yml"><img src="https://img.shields.io/github/actions/workflow/status/HELIX-Origin-Dev/helix-standards/pages.yml?branch=main&amp;label=Docs&amp;style=plastic&amp;labelColor=090b12" alt="Docs" height="22" /></a>
  <a href="https://github.com/HELIX-Origin-Dev/helix-standards"><img src="https://img.shields.io/badge/Agents-All_Major_Agents-818cf8?style=plastic&amp;labelColor=090b12" alt="All major agents" height="22" /></a>
  <a href="https://github.com/HELIX-Origin-Dev/helix-standards/blob/main/LICENSE"><img src="https://img.shields.io/badge/License-MIT-38bdf8?style=plastic&amp;labelColor=090b12" alt="License: MIT" height="22" /></a>
</p>

![HELIX Standards TUI — three-pane catalog browser](/assets/img/tui-preview.png)
## Architecture & Discovery

Antigravity discovers the plugin automatically once cloned or installed under the global plugins directory (`~/.gemini/config/plugins/helix-standards` or your configured `ANTIGRAVITY_PLUGINS_DIR`):

```mermaid
flowchart LR
    Repo["HELIX Standards Plugin Bundle"] --> Manifest["plugin.json (Name, Logo, Metadata)"]
    Repo --> AlwaysOn["rules/helix-standards.md (Always On)"]
    Repo --> OnDemand["skills/*/SKILL.md (Progressive Disclosure)"]
    Repo --> Templates["templates/ (agents, automation, tests)"]
    Repo --> Tui["tools/ TUI (Windows / Linux / macOS)"]
    AlwaysOn --> Guardrails["Execution, Per-OS Security & Git/gh Rules"]
    OnDemand --> Ops["git-gh-ops / helix-platform / release-notes / verify / research"]
```

## Quick Navigation

- **[Installation & Reinstall](/getting-started/installation/)** — Set up HELIX Standards on a new Windows, macOS, or Linux workstation using direct `git clone` or configurable installer scripts.
- **[Engineering & Security Standards](/rules/global-standards/)** — Full reference for always-on execution, UI threading, per-OS security, Git/GitHub CLI discipline, and branding standards.
- **[Skills Overview](/skills/)** — Reference for all 6 bundled on-demand skills (agent-agnostic SKILL.md format).
- **[Validation & GitHub Actions](/contributing/validation-and-ci/)** — Local schema/path-hygiene checks and automated CI/Pages/cleanup workflows.
- **[Automation Templates](https://github.com/HELIX-Origin-Dev/helix-standards/tree/main/templates/automation)** — PR/issue/label automation suite (labeler, label sync, stale, triage, Dependabot auto-merge, CodeQL) in `templates/automation/`.
- **[Agent Integrations](https://github.com/HELIX-Origin-Dev/helix-standards/tree/main/templates/agents)** — Distribution templates for all major agents in `templates/agents/`, browsable via the cross-platform TUI in `tools/`.
