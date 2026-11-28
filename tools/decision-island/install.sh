#!/bin/bash
# Installs Decision Island for the current user.
#
#   ./install.sh
#
# 1. Checks the requirements.
# 2. Builds the popup from source in a temporary folder.
# 3. Copies the tool to ~/.claude/decision-island (keeps an existing config.json).
# 4. Adds three hooks to ~/.claude/settings.json (backs it up first).
# 5. Installs the /island command to ~/.claude/commands/island.md.
#
# Safe to run again: it updates the files and does not add the hooks twice.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"
DEST="$CLAUDE_DIR/decision-island"
SETTINGS="$CLAUDE_DIR/settings.json"
COMMAND_FILE="$CLAUDE_DIR/commands/island.md"

fail() { echo "error: $*" >&2; exit 1; }
warn() { echo "warning: $*" >&2; }

check_requirements() {
  [ "$(uname -s)" = "Darwin" ] || fail "Decision Island runs on macOS only."
  [ "$(uname -m)" = "arm64" ] || fail "Decision Island is built for Apple Silicon (arm64)."
  local major
  major="$(sw_vers -productVersion | cut -d. -f1)"
  [ "$major" -ge 14 ] || fail "macOS 14 or later is needed (found $(sw_vers -productVersion))."
  command -v swiftc >/dev/null || fail "swiftc not found. Install Xcode or run: xcode-select --install"
  command -v python3 >/dev/null || fail "python3 not found."
  [ -x /bin/zsh ] || fail "/bin/zsh not found (build.sh uses it)."
  command -v claude >/dev/null || warn "claude not found on PATH. The hooks only run inside Claude Code."
}

build() {
  STAGE="$(mktemp -d)"
  trap 'rm -rf "$STAGE"' EXIT
  mkdir -p "$STAGE/hooks"
  cp -R "$HERE/src" "$HERE/samples" "$STAGE/"
  cp "$HERE"/hooks/*.py "$STAGE/hooks/"
  cp "$HERE/build.sh" "$HERE/island" "$STAGE/"
  echo "building the popup (this takes a minute)"
  /bin/zsh "$STAGE/build.sh" >/dev/null || fail "build failed. Nothing was installed."
}

copy_files() {
  mkdir -p "$DEST"
  rm -rf "$DEST/src" "$DEST/hooks" "$DEST/samples" "$DEST/bin"
  cp -R "$STAGE/src" "$STAGE/hooks" "$STAGE/samples" "$STAGE/bin" "$DEST/"
  cp "$STAGE/build.sh" "$STAGE/island" "$DEST/"
  chmod +x "$DEST/build.sh" "$DEST/island" "$DEST"/hooks/*.py
  if [ -f "$DEST/config.json" ]; then
    echo "kept your existing $DEST/config.json"
  else
    cp "$HERE/config.json" "$DEST/config.json"
  fi
  echo "installed files to $DEST"
}

check_settings() {
  local other
  other="$(python3 "$HERE/scripts/settings_hooks.py" check "$SETTINGS")" \
    || fail "could not read $SETTINGS. Nothing was installed."
  if [ -n "$other" ]; then
    warn "another copy of the island hook is already in $SETTINGS:"
    echo "$other" >&2
    warn "remove it, or you will see two popups for each question."
  fi
}

add_hooks() {
  python3 "$HERE/scripts/settings_hooks.py" add "$SETTINGS" \
    || fail "could not update $SETTINGS."
}

install_command() {
  mkdir -p "$(dirname "$COMMAND_FILE")"
  if [ -f "$COMMAND_FILE" ] && ! grep -q "decision-island" "$COMMAND_FILE"; then
    local backup
    backup="$COMMAND_FILE.bak-$(date +%Y%m%d-%H%M%S)"
    mv "$COMMAND_FILE" "$backup"
    echo "moved your existing /island command to $backup"
  fi
  cp "$HERE/commands/island.md" "$COMMAND_FILE"
  echo "installed the /island command"
}

check_requirements
check_settings
build
copy_files
add_hooks
install_command

echo
echo "Done. Start a new Claude Code session to load the hooks."
echo "Try it:  $DEST/island test"
