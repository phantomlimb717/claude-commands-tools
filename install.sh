#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="$HOME/.claude/commands"

mkdir -p "$DEST"

count=0
for f in "$SCRIPT_DIR"/*.md; do
  name="$(basename "$f")"
  if [[ "$name" == "README.md" ]]; then
    continue
  fi
  cp "$f" "$DEST/$name"
  echo "  installed: $name"
  ((count++))
done

echo ""
echo "$count command(s) installed to $DEST"
