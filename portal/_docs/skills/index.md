---
title: "Skills Overview"
description: "Compatible agents load skills using progressive disclosure: only each skill's name and description sit in context by default, and full SKILL.md instructions load on demand when a task matches."
slug: "skills"
category: "Skills Reference"
weight: 3
---

Compatible agents load **skills** using progressive disclosure: only each skill's `name` and `description` sit in context by default, and full `SKILL.md` instructions load on demand when a task matches. (Antigravity discovers them via the plugin manifest; other agents can install them from `skills/` directly — see the Agent Integrations templates.)

## Bundled Skills

| Skill | Activation Context | Reference |
|---|---|---|
| `git-gh-ops` | Multi-repo `git` commits, `.gitignore` checks, branch lifecycle, `gh` release publishing, and Actions inspection | [Git & GitHub CLI Operations](/skills/git-gh-ops/) |
| `helix-platform` | GitHub Pages workflow deploys, `*.helix-origin.club` routing, Obsidian portal styling, repo automation/topics/root-files standards, agent integrations, and org portal/profile sync | [HELIX Platform & Pages](/skills/helix-platform/) |
| `electron` | Building, packaging, releasing, or auditing a remaining (legacy) HELIX Electron app — Electron-only mechanisms (IPC contract, platform layer, Modern-XP shell, packaging/installer, Electron verification lanes); shared coding topics live in the primary Coding standards | — |
| `tauri` | Building, packaging, releasing, or auditing HELIX Tauri v2 apps (native-webview rules, config/per-OS merges, Rust platform modules, command/bridge contract, capabilities, plugin baseline, template store, Taurifier-native builds, per-OS packaging) | [Tauri App Standards](/skills/tauri/) |
| `release` | Starting or checking semantic release preparation without premature version bumps | [Release, Research & Verification](/skills/release-and-verify/) |
| `release-notes` | Proposing SemVer bumps and authoring emoji-structured release notes at release time | [Release, Research & Verification](/skills/release-and-verify/) |
| `research` | Opt-in pre-edit online verification with structured local research logs | [Release, Research & Verification](/skills/release-and-verify/) |
| `verify` | Read-only local hygiene, secret scan, and targeted test verification without looping | [Release, Research & Verification](/skills/release-and-verify/) |

## How Loading Works

```mermaid
flowchart LR
    Start["Agent boots<br/>skill index in context"] --> Meta["Name + description<br/>visible for every skill"]
    Meta --> Match{"Task matches<br/>a skill's context?"}
    Match -->|no| Idle["Skill stays dormant<br/>(zero instruction cost)"]
    Match -->|yes| Load["Load full SKILL.md<br/>on demand"]
    Load --> Act["Follow skill instructions<br/>for this task only"]
```

> [!NOTE]
> Progressive disclosure keeps always-on context small: the index above is what an agent sees by default, and a skill's full instructions (plus its `references/` files, when listed) load only when the activation context actually matches the task at hand.
