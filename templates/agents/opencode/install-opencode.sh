#!/usr/bin/env bash
# OpenCode installation support: wire the canonical HELIX rules
# into the global OpenCode config so every session loads them.
#   1. Copy the universal AGENTS.md template to the global config
#      dir (loads first, in every session regardless of cwd).
#   2. Ensure the global config's `instructions` array lists the
#      live rules file in this checkout, so the standards load
#      in every session regardless of where it starts.
#   3. When --workspace-agents is given, wire that AGENTS.md
#      into the workspace-local .opencode/opencode.jsonc (never
#      the global config), so workspace rules also load for
#      sessions rooted in sub-projects below the workspace.
# Existing files are backed up (.bak-<timestamp>) before edits.
# Usage: install-opencode.sh [--standards-path DIR]
#        [--workspace-agents PATH] [--config-dir DIR] [--dry-run]
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/../../.." && pwd)
CONFIG_DIR=${OPENCODE_CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/opencode}
WORKSPACE_AGENTS=''
DRY_RUN=0

while [ $# -gt 0 ]; do
  case "$1" in
    --standards-path) REPO_ROOT=$(CDPATH= cd -- "$2" && pwd); shift 2 ;;
    --workspace-agents) WORKSPACE_AGENTS=$2; shift 2 ;;
    --config-dir) CONFIG_DIR=$2; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done

RULES_PATH="$REPO_ROOT/rules/helix-standards.md"
TEMPLATE_AGENTS="$REPO_ROOT/templates/agents/AGENTS.md"
[ -f "$RULES_PATH" ] || { echo "helix-standards rules not found: $RULES_PATH" >&2; exit 1; }
[ -f "$TEMPLATE_AGENTS" ] || { echo "AGENTS.md template not found: $TEMPLATE_AGENTS" >&2; exit 1; }

backup_once() {
  if [ -f "$1" ]; then
    bak="$1.bak-$(date +%Y%m%d%H%M%S)"
    if [ "$DRY_RUN" -eq 1 ]; then
      echo "[dry-run] backup $1 -> $bak"
    else
      cp -p "$1" "$bak"
      echo "[OK] backup $1 -> $bak"
    fi
  fi
}

json_string() {
  # Minimal JSON string escaping for filesystem paths.
  printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'
}

echo "ConfigDir:       $CONFIG_DIR"
echo "Standards rules: $RULES_PATH"
echo "Workspace AGENTS: ${WORKSPACE_AGENTS:-'(not added)'}"

# 1. Global AGENTS.md (universal template).
TARGET_AGENTS="$CONFIG_DIR/AGENTS.md"
if [ -f "$TARGET_AGENTS" ] && cmp -s "$TARGET_AGENTS" "$TEMPLATE_AGENTS"; then
  echo '[OK] global AGENTS.md already matches the template'
else
  backup_once "$TARGET_AGENTS"
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "[dry-run] copy $TEMPLATE_AGENTS -> $TARGET_AGENTS"
  else
    mkdir -p "$CONFIG_DIR"
    cp "$TEMPLATE_AGENTS" "$TARGET_AGENTS"
    echo "[OK] installed global AGENTS.md -> $TARGET_AGENTS"
  fi
fi

# 2. instructions wiring in the global config (jsonc preferred).
CONFIG_FILE=''
for candidate in opencode.jsonc opencode.json; do
  if [ -f "$CONFIG_DIR/$candidate" ]; then CONFIG_FILE="$CONFIG_DIR/$candidate"; break; fi
done

WANT_PATHS="$RULES_PATH"

entries_for() {
  # Print comma-terminated JSON string lines for each wanted path
  # missing from config file $1 (all of them when $1 is missing).
  printf '%s\n' "$WANT_PATHS" | while IFS= read -r p; do
    if [ -z "$p" ]; then continue; fi
    if [ -n "${1:-}" ] && grep -qF "$p" "$1"; then continue; fi
    printf '    "%s",\n' "$(json_string "$p")"
  done
}

if [ -z "$CONFIG_FILE" ]; then
  CONFIG_FILE="$CONFIG_DIR/opencode.jsonc"
  if [ "$DRY_RUN" -eq 1 ]; then
    echo "[dry-run] create $CONFIG_FILE with instructions"
  else
    mkdir -p "$CONFIG_DIR"
    {
      echo '{'
      echo '  "$schema": "https://opencode.ai/config.json",'
      echo '  "instructions": ['
      entries_for ''
      echo '  ]'
      echo '}'
    } > "$CONFIG_FILE"
    echo "[OK] created $CONFIG_FILE with instructions"
  fi
else
  MISSING=$(entries_for "$CONFIG_FILE")
  if [ -z "$MISSING" ]; then
    echo "[OK] instructions already wired in $CONFIG_FILE"
  else
    backup_once "$CONFIG_FILE"
    if [ "$DRY_RUN" -eq 1 ]; then
      echo "[dry-run] add to instructions in $CONFIG_FILE:"
      printf '%s\n' "$MISSING"
    else
      TMP=$(mktemp)
      if grep -q '"instructions"' "$CONFIG_FILE"; then
        # Insert missing entries right after the opening bracket
        # line (each inserted line carries its trailing comma).
        awk -v ins="$MISSING" '
          seen { print; next }
          /"instructions"[[:space:]]*:/ && /\[/ {
            sub(/\[[[:space:]]*\]/, "[\n" ins "]")
            print; seen=1; next
          }
          { print }' "$CONFIG_FILE" > "$TMP"
        # One-line empty-array form needs the substitute above to
        # have fired; if the array was multi-line the awk printed
        # the opening line unchanged and the insert landed via
        # sub() on that same line only when [] was present. Fall
        # back to after-line insertion when nothing was added.
        if ! grep -qF "$(printf '%s\n' "$MISSING" | head -n 1 | sed 's/^[[:space:]]*//; s/,$//')" "$TMP"; then
          awk -v ins="$MISSING" '
            done { print; next }
            /"instructions"[[:space:]]*:/ && /\[/ { print; printf "%s\n", ins; done=1; next }
            { print }' "$CONFIG_FILE" > "$TMP.2"
          mv "$TMP.2" "$TMP"
        fi
      else
        awk -v ins="$MISSING" '
          NR==1 { print; printf "  \"instructions\": [\n%s  ],\n", ins; next }
          { print }' "$CONFIG_FILE" > "$TMP"
      fi
      mv "$TMP" "$CONFIG_FILE"
      echo "[OK] instructions added to $CONFIG_FILE"
    fi
  fi
fi

# 3. Workspace-local wiring: <workspace>/.opencode/opencode.jsonc
#    listing the workspace AGENTS.md (never the global config).
if [ -n "$WORKSPACE_AGENTS" ]; then
  WS_ROOT=$(dirname "$WORKSPACE_AGENTS")
  LOCAL_DIR="$WS_ROOT/.opencode"
  LOCAL_FILE="$LOCAL_DIR/opencode.jsonc"
  if [ ! -f "$LOCAL_FILE" ] && [ -f "$LOCAL_DIR/opencode.json" ]; then
    LOCAL_FILE="$LOCAL_DIR/opencode.json"
  fi
  ENTRY="    \"$(json_string "$WORKSPACE_AGENTS")\","
  if [ -f "$LOCAL_FILE" ] && grep -qF "$WORKSPACE_AGENTS" "$LOCAL_FILE"; then
    echo "[OK] instructions already wired in $LOCAL_FILE"
  elif [ ! -f "$LOCAL_FILE" ]; then
    if [ "$DRY_RUN" -eq 1 ]; then
      echo "[dry-run] create $LOCAL_FILE with workspace instructions"
    else
      mkdir -p "$LOCAL_DIR"
      {
        echo '{'
        echo '  "$schema": "https://opencode.ai/config.json",'
        echo '  "instructions": ['
        printf '%s\n' "$ENTRY"
        echo '  ]'
        echo '}'
      } > "$LOCAL_FILE"
      echo "[OK] created $LOCAL_FILE with instructions"
    fi
  else
    backup_once "$LOCAL_FILE"
    if [ "$DRY_RUN" -eq 1 ]; then
      echo "[dry-run] add to instructions in $LOCAL_FILE:"
      printf '%s\n' "$ENTRY"
    else
      TMP=$(mktemp)
      if grep -q '"instructions"' "$LOCAL_FILE"; then
        awk -v ins="$ENTRY" '
          seen { print; next }
          /"instructions"[[:space:]]*:/ && /\[/ {
            sub(/\[[[:space:]]*\]/, "[\n" ins "]")
            print; seen=1; next
          }
          { print }' "$LOCAL_FILE" > "$TMP"
        if ! grep -qF "$(printf '%s' "$ENTRY" | sed 's/^[[:space:]]*//; s/,$//')" "$TMP"; then
          awk -v ins="$ENTRY" '
            done { print; next }
            /"instructions"[[:space:]]*:/ && /\[/ { print; printf "%s\n", ins; done=1; next }
            { print }' "$LOCAL_FILE" > "$TMP.2"
          mv "$TMP.2" "$TMP"
        fi
      else
        awk -v ins="$ENTRY" '
          NR==1 { print; printf "  \"instructions\": [\n%s  ],\n", ins; next }
          { print }' "$LOCAL_FILE" > "$TMP"
      fi
      mv "$TMP" "$LOCAL_FILE"
      echo "[OK] instructions added to $LOCAL_FILE"
    fi
  fi
fi

echo 'OpenCode reloads config live; use /reload only to force a full reload.'
