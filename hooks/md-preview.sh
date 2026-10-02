#!/bin/bash
[ "${TERM_PROGRAM:-}" = "iTerm.app" ] || exit 0
[ -z "${MDPREVIEW_DISABLE:-}" ] || exit 0
MDPREVIEW_BIN="${MDPREVIEW_BIN:-$HOME/.local/bin/mdpreview}"
[ -x "$MDPREVIEW_BIN" ] || exit 0
file=$(jq -r '.tool_input.file_path // empty')
case "$file" in
  *.md|*.markdown|*.MD) ;;
  *) exit 0 ;;
esac
case "$file" in
  */.claude/projects/*/memory/*) exit 0 ;;
esac
( nohup "$MDPREVIEW_BIN" "$file" </dev/null >/dev/null 2>&1 & )
exit 0
