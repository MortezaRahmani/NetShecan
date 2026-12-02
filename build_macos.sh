#!/usr/bin/env bash
# Build dist/NetShecan.app and a .dmg for macOS.
#
#   python3 -m venv .venv && source .venv/bin/activate
#   pip install -r requirements.txt pyinstaller
#   ./build_macos.sh
#
# The app reads and writes ~/Library/Application Support/NetShecan/config.json.
set -euo pipefail
cd "$(dirname "$0")"

VERSION=2.2.0
ROOT="$PWD"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# .icns from the PNG icon (flet pack wipes build/, so stage it in a temp dir).
ICONSET="$TMP/NetShecan.iconset"
mkdir -p "$ICONSET"
for s in 16 32 128 256 512; do
  sips -z $s $s assets/icons/netshecan-icon.png --out "$ICONSET/icon_${s}x${s}.png" >/dev/null
  sips -z $((s * 2)) $((s * 2)) assets/icons/netshecan-icon.png --out "$ICONSET/icon_${s}x${s}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET" -o "$TMP/NetShecan.icns"

# --specpath keeps PyInstaller from overwriting the Windows NetShecan.spec;
# --onedir gives a normal .app instead of a slow self-extracting one.
# The tray (pystray + Pillow) is disabled on macOS, so leave it out.
flet pack netshecan.py -y \
  --name NetShecan \
  --icon "$TMP/NetShecan.icns" \
  --bundle-id ir.netshecan.app \
  --product-name NetShecan \
  --product-version "$VERSION" \
  --copyright "GPL-3.0-or-later" \
  --add-data "$ROOT/assets/icons:assets/icons" \
             "$ROOT/assets/providers:assets/providers" \
             "$ROOT/assets/audio:assets/audio" \
  -- --onedir --specpath "$ROOT/build/spec" --exclude-module pystray --exclude-module PIL

# The launcher only starts the Flet window app; keep it (and the `open` helper
# it spawns) out of the Dock so the window shows a single icon. Re-sign after.
plutil -replace LSUIElement -bool true dist/NetShecan.app/Contents/Info.plist
codesign --force --sign - dist/NetShecan.app

DMG="dist/NetShecan-$VERSION-macos-$(uname -m).dmg"
hdiutil create -volname NetShecan -srcfolder dist/NetShecan.app -ov -format UDZO "$DMG" >/dev/null
echo "Built dist/NetShecan.app and $DMG"
