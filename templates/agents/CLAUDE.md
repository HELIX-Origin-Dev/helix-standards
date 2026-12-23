# HELIX Origin Standards — Claude Code

Instructions for Claude Code projects that want the HELIX Origin standards loaded.

## Always-On Rules

@rules/helix-standards.md

> Install note: copy `rules/helix-standards.md` from the
> helix-standards repo next to this file (e.g. `.claude/rules/` or the
> project root), or replace the import line above with the absolute
> path for your checkout. Canonical source:
> <https://github.com/HELIX-Origin-Dev/helix-standards/blob/main/rules/helix-standards.md>

Highlights (full text wins on any conflict):

- Be direct; no ceremony for routine edits. After 2 identical failures, stop and change approach.
- Prefer file tools over shell for file operations; re-read changed files and run relevant local checks when available.
- Mutating `git`/`gh` actions always need explicit approval; target repos explicitly (`git -C`, `gh -R`).
- Never commit secrets or local-only artifacts (`HANDOFF.md`, `.opencode/`, `.env*`, logs).
- Every project follows per-OS native security baselines (see rules).
- Coding standards are primary (purpose naming, modular structure, shared helpers, dependency/verification discipline — see rules); per-toolkit skills contain only their own mechanisms.
- Tauri apps are the current desktop/mobile standard (native webview, stock UA, no CDP — see the `tauri` skill); remaining Electron apps follow the org Electron standard (bottom-bar dock, minimal titlebar, modern-XP, bundled pinned tools, dry-run-only installer verification — see rules).

## Skills

Use the bundled skills when relevant (`electron`, `tauri`, `git-gh-ops`, `helix-platform`, `release`, `release-notes`, `research`, `verify` — see `skills/` in the helix-standards repo).
