---
title: "Skills Overview"
description: "Compatible agents load skills using progressive disclosure: only each skill's name and description sit in context by default, and full SKILL.md instructions load on demand when a"
slug: "skills"
category: "Skills Reference"
weight: 3
---

Compatible agents load **skills** using progressive disclosure: only each skill's `name` and `description` sit in context by default, and full `SKILL.md` instructions load on demand when a task matches. (Antigravity discovers them via the plugin manifest; other agents can install them from `skills/` directly — see the Agent Integrations templates.)

## Bundled Skills

| Skill | Activation Context | Reference |
|---|---|---|
| `git-gh-ops` | Multi-repo `git` commits, `.gitignore` checks, branch lifecycle, `gh` release publishing, and Actions inspection | [Git & GitHub CLI Operations](/skills/git-gh-ops/) |
| `helix-platform` | GitHub Pages workflow deploys, `*.helix-origin.club` routing, mdBook styling, repo automation/topics/root-files standards, agent integrations, and org portal/profile sync | [HELIX Platform & Pages](/skills/helix-platform/) |
| `release` | Starting or checking semantic release preparation without premature version bumps | [Release, Research & Verification](/skills/release-and-verify/) |
| `release-notes` | Proposing SemVer bumps and authoring emoji-structured release notes at release time | [Release, Research & Verification](/skills/release-and-verify/) |
| `research` | Opt-in pre-edit online verification with structured local research logs | [Release, Research & Verification](/skills/release-and-verify/) |
| `verify` | Read-only local hygiene, secret scan, and targeted test verification without looping | [Release, Research & Verification](/skills/release-and-verify/) |
