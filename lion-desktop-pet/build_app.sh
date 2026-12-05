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

ASSET_COUNT=0

bundle_asset() {
  local source="$1"
  local destination="$2"
  local expected_width="$3"
  local expected_height="$4"
  local label="$5"

  if [[ ! -f "$source" ]]; then
    echo "INFO: $label missing; native placeholder/fallback will be used."
    return 0
  fi

  local dimensions
  if ! dimensions="$(sips -g pixelWidth -g pixelHeight "$source" 2>/dev/null | awk '/pixelWidth/ { w=$2 } /pixelHeight/ { h=$2 } END { print w "x" h }')"; then
    echo "WARNING: $label could not be inspected; skipping it."
    return 0
  fi
  if [[ "$dimensions" != "${expected_width}x${expected_height}" ]]; then
    echo "WARNING: $label has dimensions $dimensions; expected ${expected_width}x${expected_height}. Skipping it."
    return 0
  fi

  mkdir -p "$(dirname "$destination")"
  cp "$source" "$destination"
  ASSET_COUNT=$((ASSET_COUNT + 1))
  echo "Bundled $label ($dimensions)."
}

bundle_asset "$ROOT/Resources/spritesheet.png" \
  "$APP_BUNDLE/Contents/Resources/spritesheet.png" 512 768 "main sprite sheet"
bundle_asset "$ROOT/Resources/Animations/lionpet_interaction_atlas.png" \
  "$APP_BUNDLE/Contents/Resources/Animations/lionpet_interaction_atlas.png" 1024 640 "interaction atlas"
bundle_asset "$ROOT/Resources/Animations/lionpet_emotions_atlas.png" \
  "$APP_BUNDLE/Contents/Resources/Animations/lionpet_emotions_atlas.png" 1024 512 "emotion atlas"
bundle_asset "$ROOT/Resources/Animations/lionpet_rewards_atlas.png" \
  "$APP_BUNDLE/Contents/Resources/Animations/lionpet_rewards_atlas.png" 1024 512 "reward atlas"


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
echo "Sprite sheets bundled: $ASSET_COUNT/4 (missing or invalid sheets use safe fallbacks)"
if [[ "${1:-}" != "--no-open" ]]; then
  open "$APP_BUNDLE"
fi
