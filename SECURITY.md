# Security Policy

## Security Posture

**HELIX Standards** distributes global Antigravity engineering rules, operational skills, and cross-platform installer scripts (`scripts/install.ps1`, `scripts/install.bat`, `scripts/install.sh`). By design:

- Installer scripts safely check filesystem reparse points/symlinks before replacing an existing plugin directory so linked source repositories are never removed recursively.
- `scripts/validate.mjs` enforces manifest key allowlists, skill frontmatter alignment, and strict hygiene scanning so zero personal machine paths or credentials enter tracked files.
- Included standards require least-privilege OS configurations (`asInvoker` on Windows, Hardened Runtime + ATS on macOS, XDG paths + `chmod` hygiene on Linux, Scoped Storage on Android, and sandboxed Electron WebViews).

## Reporting a Vulnerability

If you discover a security flaw—such as an unsafe installer path/symlink issue or secret-hygiene gap—please report it responsibly:

- Open a **Private Security Advisory** on [GitHub Security Advisories](https://github.com/HELIX-Origin-Dev/helix-standards/security/advisories/new).
- Do not publicly disclose vulnerabilities before a fix is published.
- Include your OS, shell version, reproduction steps, and expected vs. actual behavior.
