#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
PREFIX="${PREFIX:-$HOME/.local/bin}"
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
WITH_DEPS=1
WITH_HOOK=1
WITH_APP=1

usage() {
  cat <<EOF
Usage: ./install.sh [--no-deps] [--no-hook] [--no-app]

  --no-deps   skip installing mdcat, duti (brew) and mermaid-cli (npm)
  --no-hook   skip the Claude Code PostToolUse hook
  --no-app    skip building "MD Preview.app" and making it the default .md handler

Environment:
  PREFIX              install dir for the mdpreview CLI (default: ~/.local/bin)
  CLAUDE_CONFIG_DIR   Claude Code config dir (default: ~/.claude)
EOF
}

for arg in "$@"; do
  case "$arg" in
    --no-deps) WITH_DEPS=0 ;;
    --no-hook) WITH_HOOK=0 ;;
    --no-app) WITH_APP=0 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; usage; exit 1 ;;
  esac
done

[ "$(uname)" = "Darwin" ] || { echo "macOS only." >&2; exit 1; }
[ -d /Applications/iTerm.app ] || echo "Warning: iTerm2 not found in /Applications." >&2

if [ "$WITH_DEPS" = 1 ]; then
  command -v brew >/dev/null || { echo "Homebrew is required: https://brew.sh" >&2; exit 1; }
  command -v npm >/dev/null || { echo "Node.js/npm is required (brew install node)." >&2; exit 1; }
  echo "==> Installing dependencies"
  brew list mdcat >/dev/null 2>&1 || brew install mdcat
  brew list duti >/dev/null 2>&1 || brew install duti
  command -v jq >/dev/null || brew install jq
  command -v mmdc >/dev/null || npm install -g @mermaid-js/mermaid-cli
fi

echo "==> Installing mdpreview to $PREFIX"
mkdir -p "$PREFIX"
install -m 755 "$ROOT/bin/mdpreview" "$PREFIX/mdpreview"

if [ "$WITH_HOOK" = 1 ]; then
  echo "==> Installing Claude Code hook"
  mkdir -p "$CLAUDE_DIR/hooks"
  install -m 755 "$ROOT/hooks/md-preview.sh" "$CLAUDE_DIR/hooks/md-preview.sh"
  SETTINGS="$CLAUDE_DIR/settings.json"
  [ -f "$SETTINGS" ] || echo '{}' >"$SETTINGS"
  if jq -e '[.hooks.PostToolUse[]?.hooks[]?.command] | any(test("md-preview\\.sh"))' "$SETTINGS" >/dev/null; then
    echo "    hook already registered in $SETTINGS"
  else
    cp "$SETTINGS" "$SETTINGS.bak-mdpreview"
    HOOK_CMD="$CLAUDE_DIR/hooks/md-preview.sh"
    if [ "$PREFIX" != "$HOME/.local/bin" ]; then
      HOOK_CMD="MDPREVIEW_BIN=$PREFIX/mdpreview $HOOK_CMD"
    fi
    jq --arg cmd "$HOOK_CMD" '.hooks.PostToolUse = ([{"matcher":"Write|Edit|MultiEdit","hooks":[{"type":"command","command":$cmd,"timeout":10}]}] + (.hooks.PostToolUse // []))' \
      "$SETTINGS.bak-mdpreview" >"$SETTINGS"
    echo "    registered in $SETTINGS (backup: $SETTINGS.bak-mdpreview)"
  fi
fi

if [ "$WITH_APP" = 1 ]; then
  echo "==> Building MD Preview.app"
  MDPREVIEW_BIN="$PREFIX/mdpreview" "$ROOT/app/build-app.sh"
fi

cat <<EOF

Done.

Optional: make Cmd+click on .md paths open the preview pane.
  iTerm2 > Settings > Profiles > (profile) > Advanced > Semantic History
  Choose "Run command..." and enter:
    $PREFIX/mdpreview \\1 \\5

Try it:
  $PREFIX/mdpreview $ROOT/examples/sample.md
EOF
