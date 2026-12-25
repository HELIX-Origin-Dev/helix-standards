# Agent Integration Templates

Canonical starter files that wire the HELIX Origin standards into the major coding agents. These are **distribution templates**: copy (or link) them into a target project/repo's agent configuration location. They intentionally stay short pointers to the canonical rules (`rules/helix-standards.md` in this repo) so there is exactly one source of truth.

| Agent(s) | Template | Install target in the project |
|---|---|---|
| Codex, OpenCode, and other `AGENTS.md` readers | `AGENTS.md` | Repo root `AGENTS.md` (note: in HELIX project repos a locally generated root `AGENTS.md` is gitignored per the agent-artifact standard — commit it only intentionally, or keep the pointer in the repo root as a deliberate product file with a negated gitignore rule like this repo's) |
| Claude Code | `CLAUDE.md` | Repo root `CLAUDE.md`, plus copy `rules/helix-standards.md` next to it (e.g. `.claude/rules/`) to satisfy the import |
| Muse | `copilot/muse-instructions.md` | `.github/muse-instructions.md` |
| Cursor | `cursor/rules/helix-standards.mdc` | `.cursor/rules/helix-standards.mdc` |
| Antigravity | (plugin layout) | Install via `scripts/install.ps1` / `scripts/install.sh` (plugin.json + `rules/` + `skills/`) |
| OpenCode (global) | `opencode/install-opencode.ps1` / `opencode/install-opencode.sh` | Global config dir (`~/.config/opencode/`): universal `AGENTS.md` + `instructions` wiring to this checkout's live `rules/helix-standards.md` (see `opencode/opencode.jsonc.example`) |

Verify after installing: ask the agent a standards question (e.g. "what is the branch lifecycle rule?") and confirm it can cite the canonical rules rather than improvising.

Browse these templates interactively with the cross-platform TUI: `tools/app.ps1` → **Agent Integrations** category.
