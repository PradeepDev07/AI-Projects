#!/bin/bash
set -euo pipefail

APP_NAME="LionPet"
ROOT="$(cd "$(dirname "$0")" && pwd)"
BUILD_DIR="$ROOT/build"
APP_BUNDLE="$BUILD_DIR/$APP_NAME.app"

# Artwork is optional during development. The app shows a native lion placeholder
# until the new transparent sprite sheets are supplied.
rm -rf "$APP_BUNDLE"
mkdir -p "$APP_BUNDLE/Contents/MacOS" "$APP_BUNDLE/Contents/Resources/Animations"

swiftc -O \
  "$ROOT/Sources/main.swift" \
  "$ROOT/Sources/UI/"*.swift \
  "$ROOT/Sources/Character/"*.swift \
  "$ROOT/Sources/Animation/"*.swift \
  -o "$APP_BUNDLE/Contents/MacOS/$APP_NAME"

if [[ -f "$ROOT/Resources/spritesheet.png" ]]; then
  cp "$ROOT/Resources/spritesheet.png" "$APP_BUNDLE/Contents/Resources/spritesheet.png"
fi
if [[ -f "$ROOT/Resources/Animations/lionpet_interaction_atlas.png" ]]; then
  cp "$ROOT/Resources/Animations/lionpet_interaction_atlas.png" "$APP_BUNDLE/Contents/Resources/Animations/lionpet_interaction_atlas.png"
fi
if [[ -f "$ROOT/Resources/Animations/lionpet_emotions_atlas.png" ]]; then
  cp "$ROOT/Resources/Animations/lionpet_emotions_atlas.png" "$APP_BUNDLE/Contents/Resources/Animations/lionpet_emotions_atlas.png"
fi

cat > "$APP_BUNDLE/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key><string>$APP_NAME</string>
  <key>CFBundleIdentifier</key><string>com.pradeepdev07.lionpet</string>
  <key>CFBundleName</key><string>$APP_NAME</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>LSUIElement</key><true/>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
PLIST

echo "Built $APP_BUNDLE (artwork is optional; native placeholder used when sheets are absent)"
if [[ "${1:-}" != "--no-open" ]]; then
  open "$APP_BUNDLE"
fi
