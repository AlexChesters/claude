#!/usr/bin/env bash
#
# Symlink every file under ./config into ~/.claude, keeping the same
# relative paths. Existing files are moved aside to <name>.bak first.
#
# Usage:
#   ./install.sh              link files (safe to re-run)
#   ./install.sh --dry-run    show what would happen, change nothing
#   ./install.sh --uninstall  remove the links and restore any .bak files
#
# Set CLAUDE_DIR to target somewhere other than ~/.claude.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_DIR="$REPO_DIR/config"
TARGET_DIR="${CLAUDE_DIR:-$HOME/.claude}"

mode="install"
dry_run=false
for arg in "$@"; do
  case "$arg" in
    --dry-run) dry_run=true ;;
    --uninstall) mode="uninstall" ;;
    -h|--help) sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; exit 1 ;;
  esac
done

run() {
  if $dry_run; then
    echo "  [dry-run] $*"
  else
    "$@"
  fi
}

if [ ! -d "$SOURCE_DIR" ]; then
  echo "No config directory found at $SOURCE_DIR" >&2
  exit 1
fi

echo "Repo:   $SOURCE_DIR"
echo "Target: $TARGET_DIR"
echo

find "$SOURCE_DIR" -type f ! -name '.DS_Store' | sort | while IFS= read -r src; do
  rel="${src#"$SOURCE_DIR"/}"
  dest="$TARGET_DIR/$rel"

  if [ "$mode" = "install" ]; then
    if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
      echo "ok       $rel (already linked)"
      continue
    fi

    run mkdir -p "$(dirname "$dest")"

    if [ -e "$dest" ] || [ -L "$dest" ]; then
      backup="$dest.bak"
      if [ -e "$backup" ] || [ -L "$backup" ]; then
        backup="$dest.bak.$(date +%Y%m%d%H%M%S)"
      fi
      echo "backup   $rel -> $(basename "$backup")"
      run mv "$dest" "$backup"
    fi

    echo "link     $rel"
    run ln -s "$src" "$dest"
  else
    if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
      echo "unlink   $rel"
      run rm "$dest"
      if [ -e "$dest.bak" ]; then
        echo "restore  $rel.bak"
        run mv "$dest.bak" "$dest"
      else
        echo "copy     $rel (no backup found, copying repo version in place)"
        run cp "$src" "$dest"
      fi
    else
      echo "skip     $rel (not linked to this repo)"
    fi
  fi
done

echo
echo "Done."
