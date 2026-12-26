#!/usr/bin/env bash
# install.sh — Install arch-skills locally or directly from GitHub.
# Usage:
#   ./install.sh [--all] [--skill <name> ...] [--target global|project] [--dir <path>] [--list] [--help]

set -euo pipefail

REPO_ARCHIVE_URL="https://github.com/XXGxiaoyu/arch-skills/archive/refs/heads/main.tar.gz"
INSTALL_ALL=1
TARGET="global"
TARGET_DIR=""
LIST_ONLY=0
SELECTED_SKILLS=()

usage() {
  cat <<'EOF'
Usage: install.sh [options]

Options:
  --all                   Install all available skills (default)
  --skill <name>          Install a specific skill (repeatable; disables --all)
  --target global|project Install into ~/.agents/skills (default) or <dir>/.agents/skills
  --dir <path>            Project directory when using --target project (default: current directory)
  --list                  List available skills and exit
  --help, -h              Show this help message
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --all)
      INSTALL_ALL=1
      shift
      ;;
    --skill)
      if [ "$#" -lt 2 ]; then
        echo "[ERROR] --skill requires a skill name." >&2
        exit 1
      fi
      INSTALL_ALL=0
      SELECTED_SKILLS+=("$2")
      shift 2
      ;;
    --target)
      if [ "$#" -lt 2 ]; then
        echo "[ERROR] --target requires 'global' or 'project'." >&2
        exit 1
      fi
      TARGET="$2"
      shift 2
      ;;
    --dir)
      if [ "$#" -lt 2 ]; then
        echo "[ERROR] --dir requires a path." >&2
        exit 1
      fi
      TARGET_DIR="$2"
      shift 2
      ;;
    --list)
      LIST_ONLY=1
      shift
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    *)
      echo "[ERROR] Unknown argument: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

case "$TARGET" in
  global)
    DEST_ROOT="${HOME}/.agents/skills"
    ;;
  project)
    BASE_DIR="${TARGET_DIR:-$PWD}"
    DEST_ROOT="${BASE_DIR}/.agents/skills"
    ;;
  *)
    echo "[ERROR] Invalid --target value: $TARGET (expected 'global' or 'project')." >&2
    exit 1
    ;;
esac

TMP_DIR=""
cleanup() {
  if [ -n "$TMP_DIR" ] && [ -d "$TMP_DIR" ]; then
    rm -rf "$TMP_DIR"
  fi
}
trap cleanup EXIT

SCRIPT_DIR=""
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi

if [ -n "$SCRIPT_DIR" ] && [ -d "${SCRIPT_DIR}/skills" ]; then
  SRC_SKILLS_DIR="${SCRIPT_DIR}/skills"
else
  if ! command -v curl >/dev/null 2>&1 || ! command -v tar >/dev/null 2>&1; then
    echo "[ERROR] Remote installation requires both 'curl' and 'tar'." >&2
    exit 1
  fi
  TMP_DIR="$(mktemp -d)"
  echo "Downloading arch-skills archive..."
  curl -fsSL "$REPO_ARCHIVE_URL" | tar -xzf - -C "$TMP_DIR"
  SRC_SKILLS_DIR="$(find "$TMP_DIR" -maxdepth 2 -type d -name skills | head -n 1)"
  if [ -z "$SRC_SKILLS_DIR" ] || [ ! -d "$SRC_SKILLS_DIR" ]; then
    echo "[ERROR] Could not locate skills/ inside downloaded archive." >&2
    exit 1
  fi
fi

AVAILABLE=()
for d in "$SRC_SKILLS_DIR"/*; do
  [ -d "$d" ] && [ -f "$d/SKILL.md" ] && AVAILABLE+=("$(basename "$d")")
done

if [ "$LIST_ONLY" -eq 1 ]; then
  echo "Available skills:"
  for s in "${AVAILABLE[@]}"; do
    echo "  - $s"
  done
  exit 0
fi

if [ "$INSTALL_ALL" -eq 1 ]; then
  TO_INSTALL=("${AVAILABLE[@]}")
else
  TO_INSTALL=("${SELECTED_SKILLS[@]}")
fi

if [ "${#TO_INSTALL[@]}" -eq 0 ]; then
  echo "[ERROR] No skills selected for installation." >&2
  exit 1
fi

mkdir -p "$DEST_ROOT"

for s in "${TO_INSTALL[@]}"; do
  SRC_PATH="${SRC_SKILLS_DIR}/${s}"
  if [ ! -d "$SRC_PATH" ] || [ ! -f "$SRC_PATH/SKILL.md" ]; then
    echo "[ERROR] Unknown skill: $s" >&2
    echo "Available: ${AVAILABLE[*]}" >&2
    exit 1
  fi
  DEST_PATH="${DEST_ROOT}/${s}"
  rm -rf "$DEST_PATH"
  cp -R "$SRC_PATH" "$DEST_PATH"
  find "$DEST_PATH" -type f -name "*.sh" -exec chmod +x {} +
  echo "[OK] Installed '$s' -> $DEST_PATH"
done

echo "Done. Installed ${#TO_INSTALL[@]} skill(s) into $DEST_ROOT"
