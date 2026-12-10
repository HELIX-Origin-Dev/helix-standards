#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

CONFIG_DIR="${ANTIGRAVITY_CONFIG_DIR:-${HOME}/.gemini/config}"
PLUGINS_DIR="${ANTIGRAVITY_PLUGINS_DIR:-}"
PLUGIN_NAME="${HELIX_STANDARDS_PLUGIN_NAME:-helix-standards}"
TARGET_DIR="${HELIX_STANDARDS_TARGET_DIR:-}"
LINK_MODE=0
CLEAN_LEGACY=0

while [ $# -gt 0 ]; do
  case "$1" in
    --config-dir)
      CONFIG_DIR="$2"
      shift 2
      ;;
    --plugins-dir)
      PLUGINS_DIR="$2"
      shift 2
      ;;
    --plugin-name)
      PLUGIN_NAME="$2"
      shift 2
      ;;
    --target)
      TARGET_DIR="$2"
      shift 2
      ;;
    --link)
      LINK_MODE=1
      shift
      ;;
    --clean-legacy)
      CLEAN_LEGACY=1
      shift
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 1
      ;;
  esac
done

if [ -z "${PLUGINS_DIR}" ]; then
  PLUGINS_DIR="${CONFIG_DIR}/plugins"
fi
if [ -z "${TARGET_DIR}" ]; then
  TARGET_DIR="${PLUGINS_DIR}/${PLUGIN_NAME}"
fi

if [ ! -f "${REPO_ROOT}/plugin.json" ]; then
  echo "plugin.json not found in repository root: ${REPO_ROOT}" >&2
  exit 1
fi

mkdir -p "$(dirname "${TARGET_DIR}")"

REAL_REPO="$(cd "${REPO_ROOT}" && pwd -P)"
if [ -d "${TARGET_DIR}" ] && [ ! -L "${TARGET_DIR}" ]; then
  REAL_TARGET="$(cd "${TARGET_DIR}" && pwd -P)"
  if [ "${REAL_REPO}" = "${REAL_TARGET}" ]; then
    echo "Plugin is already checked out directly at ${TARGET_DIR}."
    exit 0
  fi
fi

if [ -L "${TARGET_DIR}" ]; then
  rm -f "${TARGET_DIR}"
elif [ -e "${TARGET_DIR}" ]; then
  rm -rf "${TARGET_DIR}"
fi

if [ "${LINK_MODE}" -eq 1 ]; then
  ln -s "${REPO_ROOT}" "${TARGET_DIR}"
  echo "[OK] Linked ${TARGET_DIR} -> ${REPO_ROOT}"
else
  mkdir -p "${TARGET_DIR}"
  for file in plugin.json README.md LICENSE; do
    if [ -f "${REPO_ROOT}/${file}" ]; then
      cp -f "${REPO_ROOT}/${file}" "${TARGET_DIR}/${file}"
    fi
  done
  for dir in assets rules skills; do
    if [ -d "${REPO_ROOT}/${dir}" ]; then
      cp -R "${REPO_ROOT}/${dir}" "${TARGET_DIR}/${dir}"
    fi
  done
  echo "[OK] Installed HELIX Standards into ${TARGET_DIR}"
fi

if [ "${CLEAN_LEGACY}" -eq 1 ]; then
  LEGACY_DIR="${PLUGINS_DIR}/migrated-settings"
  if [ -L "${LEGACY_DIR}" ]; then
    rm -f "${LEGACY_DIR}"
    echo "[OK] Removed legacy plugin symlink: ${LEGACY_DIR}"
  elif [ -d "${LEGACY_DIR}" ]; then
    rm -rf "${LEGACY_DIR}"
    echo "[OK] Removed legacy plugin directory: ${LEGACY_DIR}"
  fi
fi
