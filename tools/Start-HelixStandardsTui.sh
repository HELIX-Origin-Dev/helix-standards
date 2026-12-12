#!/usr/bin/env sh
# HELIX Standards TUI launcher for Linux/macOS (requires PowerShell 7+).
set -eu
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
exec pwsh -NoProfile -File "$SCRIPT_DIR/Start-HelixStandardsTui.ps1" "$@"
