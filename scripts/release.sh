#!/bin/bash
# Builds CoPi.app, signs it, wraps it in a DMG and notarizes it when possible.
#   scripts/release.sh            -> dist/CoPi.dmg
# Signing: uses the first "Developer ID Application" identity in your keychain (or $SIGN_IDENTITY);
# without one the app stays ad-hoc signed. Notarization runs when the notarytool profile
# $NOTARY_PROFILE (default "soundpath-notary", shared with SoundPath) exists.
set -euo pipefail
cd "$(dirname "$0")/.."

./build.sh   # builds, runs the self-checks, writes CoPi.app
APP=CoPi.app
NOTARY_PROFILE="${NOTARY_PROFILE:-soundpath-notary}"

xattr -cr "$APP"
IDENTITY="${SIGN_IDENTITY:-$(security find-identity -v -p codesigning | sed -n 's/.*"\(Developer ID Application:[^"]*\)".*/\1/p' | head -1)}"
if [ -n "$IDENTITY" ]; then
  echo "== signing as $IDENTITY"
  codesign --force --options runtime --timestamp -s "$IDENTITY" "$APP"
else
  echo "== no Developer ID found: ad-hoc signed"
fi
codesign --verify --strict "$APP"

echo "== dmg"
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
rm -rf dist && mkdir -p dist "$WORK/dmg"
cp -R "$APP" "$WORK/dmg/"
ln -s /Applications "$WORK/dmg/Applications"
# Lay out the window in Finder (stored in the volume's .DS_Store): big icons, CoPi left,
# Applications right, a small window centred on a 1710×1107 screen.
hdiutil create -volname CoPi -srcfolder "$WORK/dmg" -ov -format UDRW "$WORK/rw.dmg" >/dev/null
VOLUME=$(hdiutil attach -readwrite -noverify -noautoopen "$WORK/rw.dmg" | sed -n 's|.*\(/Volumes/.*\)$|\1|p' | head -1)
osascript <<APPLESCRIPT
tell application "Finder"
  tell disk "$(basename "$VOLUME")"
    open
    set current view of container window to icon view
    set toolbar visible of container window to false
    set statusbar visible of container window to false
    try
      set pathbar visible of container window to false
    end try
    -- 224 pt of content under a 28 pt title bar, centred on a 1710×1107 screen: icons (128) with names
    -- (~24) and 36 pt free above and below.
    set bounds of container window to {585, 427, 1125, 679}
    set opts to the icon view options of container window
    set arrangement of opts to not arranged
    set icon size of opts to 128
    set text size of opts to 13
    set position of item "CoPi.app" of container window to {140, 100}
    set position of item "Applications" of container window to {400, 100}
    update without registering applications
    close
    -- Finder writes .DS_Store lazily: reopen and wait so the layout is on disk before detaching.
    delay 2
    open
    delay 2
    close
  end tell
end tell
APPLESCRIPT
sleep 2
sync
hdiutil detach "$VOLUME" >/dev/null
# Opening the volume in Finder made fseventsd write .fseventsd, which Finders that show hidden files
# display. Remove it on a mount Finder doesn't see, so nothing recreates it.
VOLUME=$(hdiutil attach -readwrite -noverify -noautoopen -nobrowse "$WORK/rw.dmg" | sed -n 's|.*\(/Volumes/.*\)$|\1|p' | head -1)
rm -rf "$VOLUME/.fseventsd"
hdiutil detach "$VOLUME" >/dev/null
hdiutil convert "$WORK/rw.dmg" -format UDZO -o dist/CoPi.dmg >/dev/null
[ -n "$IDENTITY" ] && codesign --timestamp -s "$IDENTITY" dist/CoPi.dmg

if [ -n "$IDENTITY" ] && xcrun notarytool history --keychain-profile "$NOTARY_PROFILE" >/dev/null 2>&1; then
  echo "== notarizing"
  xcrun notarytool submit dist/CoPi.dmg --keychain-profile "$NOTARY_PROFILE" --wait
  xcrun stapler staple dist/CoPi.dmg
  spctl --assess --type open --context context:primary-signature -v dist/CoPi.dmg
fi
echo "done: dist/CoPi.dmg ($(sed -n 's/^VERSION=\([^ ]*\).*/\1/p' build.sh))"
