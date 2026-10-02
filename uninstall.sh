#!/bin/bash
set -euo pipefail

PREFIX="${PREFIX:-$HOME/.local/bin}"
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
APP="${APP_PATH:-$HOME/Applications/MD Preview.app}"
SETTINGS="$CLAUDE_DIR/settings.json"

pkill -f "mdpreview --watch" 2>/dev/null || true
rm -f "$PREFIX/mdpreview" "$CLAUDE_DIR/hooks/md-preview.sh"

if [ -f "$SETTINGS" ]; then
  cp "$SETTINGS" "$SETTINGS.bak-mdpreview-uninstall"
  jq '.hooks.PostToolUse |= ((. // []) | map(.hooks |= map(select(.command | test("md-preview\\.sh") | not))) | map(select(.hooks | length > 0)))' \
    "$SETTINGS.bak-mdpreview-uninstall" >"$SETTINGS"
fi

rm -rf "$APP" "$HOME/.cache/mdpreview"

echo "Removed mdpreview, Claude Code hook, and MD Preview.app."
echo "Reset the default .md app in Finder: Get Info > Open with > Change All."
echo "If you set iTerm2 Semantic History to mdpreview, switch it back in Settings > Profiles > Advanced."
