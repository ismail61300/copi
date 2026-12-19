#!/bin/bash
# Builds CoPi.app (menu bar only, no Dock icon) into the project folder.
set -euo pipefail
cd "$(dirname "$0")"

VERSION=0.1.3   # bump for each release; the tag is v$VERSION
BUILD=4

swift build -c release --arch arm64 --arch x86_64   # universal: Apple Silicon and Intel
BIN="$(swift build -c release --arch arm64 --arch x86_64 --show-bin-path)/Copi"
"$BIN" --self-check

APP=CoPi.app
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
# SwiftPM records the deployment target (14.0) as the SDK version, so macOS runs the app in
# compatibility mode (old window corners and controls). Record the real SDK, as Xcode does.
# `--sdk macosx`: a bare `xcrun --show-sdk-version` can resolve to a broken SDK and print nothing.
SDK_VERSION=$(xcrun --sdk macosx --show-sdk-version 2>/dev/null || true)
[ -n "$SDK_VERSION" ] || { echo "error: no macOS SDK version (xcrun --sdk macosx --show-sdk-version)" >&2; exit 1; }
vtool -set-build-version macos 14.0 "$SDK_VERSION" -replace \
  -output "$APP/Contents/MacOS/CoPi" "$BIN"

# App icon
ICONSET=.build/AppIcon.iconset
rm -rf "$ICONSET" && mkdir -p "$ICONSET"
swift scripts/icon.swift .build/icon.png
for s in 16 32 128 256 512; do
  sips -z $s $s .build/icon.png --out "$ICONSET/icon_${s}x${s}.png" >/dev/null
  sips -z $((s*2)) $((s*2)) .build/icon.png --out "$ICONSET/icon_${s}x${s}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET" -o "$APP/Contents/Resources/AppIcon.icns"

cat > "$APP/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>CoPi</string>
  <key>CFBundleDisplayName</key><string>CoPi</string>
  <key>CFBundleIdentifier</key><string>local.copi</string>
  <key>CFBundleExecutable</key><string>CoPi</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$VERSION</string>
  <key>CFBundleVersion</key><string>$BUILD</string>
  <key>LSMinimumSystemVersion</key><string>14.0</string>
  <key>LSUIElement</key><true/>
</dict>
</plist>
EOF

codesign --force --sign - "$APP"
echo "Built $(pwd)/$APP"
