#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
MDPREVIEW_BIN="${MDPREVIEW_BIN:-$HOME/.local/bin/mdpreview}"
APP="${APP_PATH:-$HOME/Applications/MD Preview.app}"
BUNDLE_ID="${BUNDLE_ID:-io.github.mungkiice.mdpreview}"
LSREGISTER=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister

SRC=$(mktemp -t mdpreview-app).applescript
sed "s|__MDPREVIEW_BIN__|$MDPREVIEW_BIN|" "$ROOT/MDPreview.applescript" >"$SRC"

mkdir -p "$(dirname "$APP")"
rm -rf "$APP"
osacompile -o "$APP" "$SRC"
rm -f "$SRC"

PLIST="$APP/Contents/Info.plist"
plutil -replace CFBundleIdentifier -string "$BUNDLE_ID" "$PLIST"
plutil -replace LSUIElement -bool true "$PLIST"
plutil -replace CFBundleDocumentTypes -json '[{"CFBundleTypeName":"Markdown","CFBundleTypeRole":"Viewer","LSHandlerRank":"Owner","LSItemContentTypes":["net.daringfireball.markdown","public.markdown"],"CFBundleTypeExtensions":["md","markdown"]}]' "$PLIST"
codesign --force --deep -s - "$APP" 2>/dev/null
"$LSREGISTER" -f "$APP"

if [ "${SET_DEFAULT:-1}" = "1" ]; then
  duti -s "$BUNDLE_ID" net.daringfireball.markdown all
  duti -s "$BUNDLE_ID" .md all
fi

echo "Built: $APP"
echo "Default .md handler: $(duti -x md 2>/dev/null | head -1)"
