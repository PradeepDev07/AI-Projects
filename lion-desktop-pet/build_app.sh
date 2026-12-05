#!/bin/bash
set -euo pipefail

APP_NAME="LionPet"
ROOT="$(cd "$(dirname "$0")" && pwd)"
BUILD_DIR="$ROOT/build"
APP_BUNDLE="$BUILD_DIR/$APP_NAME.app"

if [[ -f "$ROOT/Resources/spritesheet.png.base64" ]]; then
  base64 -D -i "$ROOT/Resources/spritesheet.png.base64" -o "$ROOT/Resources/spritesheet.png"
fi

if [[ -f "$ROOT/Resources/Animations/lionpet_interaction_atlas.png.base64" ]]; then
  mkdir -p "$ROOT/Resources/Animations"
  base64 -D -i "$ROOT/Resources/Animations/lionpet_interaction_atlas.png.base64" -o "$ROOT/Resources/Animations/lionpet_interaction_atlas.png"
fi

if [[ -f "$ROOT/Resources/Animations/lionpet_emotions_atlas.png.base64" ]]; then
  mkdir -p "$ROOT/Resources/Animations"
  base64 -D -i "$ROOT/Resources/Animations/lionpet_emotions_atlas.png.base64" -o "$ROOT/Resources/Animations/lionpet_emotions_atlas.png"
fi

if [[ ! -f "$ROOT/Resources/spritesheet.png" ]]; then
  echo "Missing Resources/spritesheet.png. Run: python3 prepare_sprites.py"
  exit 1
fi

rm -rf "$APP_BUNDLE"
mkdir -p "$APP_BUNDLE/Contents/MacOS" "$APP_BUNDLE/Contents/Resources/Animations"

swiftc -O \
  "$ROOT/Sources/main.swift" \
  "$ROOT/Sources/Character/"*.swift \
  "$ROOT/Sources/Animation/"*.swift \
  -o "$APP_BUNDLE/Contents/MacOS/$APP_NAME"

cp "$ROOT/Resources/spritesheet.png" "$APP_BUNDLE/Contents/Resources/spritesheet.png"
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

echo "Built $APP_BUNDLE"
if [[ "${1:-}" != "--no-open" ]]; then
  open "$APP_BUNDLE"
fi
