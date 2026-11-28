#!/bin/bash
# Removes Decision Island for the current user.
#
#   ./uninstall.sh
#
# 1. Removes the Decision Island hooks from ~/.claude/settings.json
#    (backs it up first). Every other hook stays as it is.
# 2. Removes the /island command, if it is the one Decision Island installed.
# 3. Removes ~/.claude/decision-island, including its config.json.
#
# Safe to run again: it skips what is already gone.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
DEST="$CLAUDE_DIR/decision-island"
SETTINGS="$CLAUDE_DIR/settings.json"
COMMAND_FILE="$CLAUDE_DIR/commands/island.md"

if [ -f "$SETTINGS" ]; then
  python3 "$HERE/scripts/settings_hooks.py" remove "$SETTINGS" || {
    echo "error: could not update $SETTINGS. Nothing was removed." >&2
    exit 1
  }
fi

if [ -f "$COMMAND_FILE" ] && grep -q "decision-island" "$COMMAND_FILE"; then
  rm "$COMMAND_FILE"
  echo "removed the /island command"
fi

if [ -d "$DEST" ]; then
  rm -rf "$DEST"
  echo "removed $DEST"
fi

echo "Done. Start a new Claude Code session so the hooks are no longer loaded."
