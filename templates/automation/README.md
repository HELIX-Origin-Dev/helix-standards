# GitHub Automation Templates (canonical)

Copy these files into a repo's `.github/` when bootstrapping automation (mandatory per the repo automation suite standard in `rules/helix-standards.md`):

| Template | Destination | Notes |
|---|---|---|
| `labeler.yml` | `.github/labeler.yml` | Path-based PR labels |
| `labels.yml` | `.github/labels.yml` | Label taxonomy synced by `label-sync.yml` |
| `workflows/labeler.yml` | `.github/workflows/labeler.yml` | Plain `pull_request` trigger only — never `pull_request_target` (blocked by default in public repos since Dec 2026) |
| `workflows/label-sync.yml` | `.github/workflows/label-sync.yml` | Upserts `labels.yml` taxonomy |
| `workflows/stale.yml` | `.github/workflows/stale.yml` | 60d stale / 14d close |
| `workflows/triage.yml` | `.github/workflows/triage.yml` | Auto-assigns `@og-nimbi` |
| `workflows/dependabot-auto-merge.yml` | `.github/workflows/dependabot-auto-merge.yml` | Patch-only auto-merge after checks (only safe updates; org-standard PR comments) |
| `workflows/dependabot-linked-issue.yml` | `.github/workflows/dependabot-linked-issue.yml` | Every Dependabot PR (major, minor, or patch) gets its own tracking issue linked both ways; above-patch PRs stay open for manual review (never auto-merged) |
| `workflows/dependabot-release.yml` | `.github/workflows/dependabot-release.yml` | On a Dependabot merge to main: patch-bumps the version, adds the changelog entry, tags `v<next>` (normal release workflow then publishes) |
| `dependabot.yml` | `.github/dependabot.yml` | GitHub Actions ecosystem (all repos) |
| `dependabot.npm.yml` | `.github/dependabot.yml` (instead) | Adds weekly grouped npm updates — use only where `package.json` exists |
| `workflows/codeql.yml` | `.github/workflows/codeql.yml` | JavaScript/TypeScript repos only |
| `workflows/announce-to-hub.yml` | `.github/workflows/announce-to-hub.yml` | Dispatches the hub announcer on release/`portal/**` docs pushes (purpose-thread comments; warns-and-skips without `PAT_TOKEN`) |
| `ISSUE_TEMPLATE/*.yml` | `.github/ISSUE_TEMPLATE/` | Skip when a repo already has richer templates |
| `pull_request_template.md` | `.github/pull_request_template.md` | Skip when a repo already has one |
| `CODEOWNERS` | `.github/CODEOWNERS` | `* @og-nimbi` |

Privileged workflows pass `${{ secrets.PAT_TOKEN || secrets.GITHUB_TOKEN }}` (elevated org token with default-token fallback). Mandatory rule (user, 2026-12-22): never use deprecated tools or runtimes in any workflow — pin `setup-node` to the latest LTS Node only, keep every action on a major whose declared runtime is a supported LTS Node, and bump org-wide when deprecation notices appear.

After copying: commit as `feat(workflows): add PR/issue/label automation suite`, push, and confirm the **Sync Labels** run goes green (it fires automatically because `labels.yml` changed).
