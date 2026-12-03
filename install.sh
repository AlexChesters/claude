#!/usr/bin/env bash
#
# Symlink every file under ./config into ~/.claude, keeping the same
# relative paths. Existing files are moved aside to <name>.bak first.
# Safe to re-run.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_DIR="$REPO_DIR/config"
TARGET_DIR="${CLAUDE_DIR:-$HOME/.claude}"

find "$SOURCE_DIR" -type f ! -name '.DS_Store' | sort | while IFS= read -r src; do
  rel="${src#"$SOURCE_DIR"/}"
  dest="$TARGET_DIR/$rel"

  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    echo "ok      $rel"
    continue
  fi

  mkdir -p "$(dirname "$dest")"

  if [ -e "$dest" ] || [ -L "$dest" ]; then
    backup="$dest.bak"
    if [ -e "$backup" ] || [ -L "$backup" ]; then
      backup="$dest.bak.$(date +%Y%m%d%H%M%S)"
    fi
    echo "backup  $rel -> $(basename "$backup")"
    mv "$dest" "$backup"
  fi

  echo "link    $rel"
  ln -s "$src" "$dest"
done
