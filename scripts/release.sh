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
hdiutil create -volname CoPi -srcfolder "$WORK/dmg" -ov -format UDZO dist/CoPi.dmg >/dev/null
[ -n "$IDENTITY" ] && codesign --timestamp -s "$IDENTITY" dist/CoPi.dmg

if [ -n "$IDENTITY" ] && xcrun notarytool history --keychain-profile "$NOTARY_PROFILE" >/dev/null 2>&1; then
  echo "== notarizing"
  xcrun notarytool submit dist/CoPi.dmg --keychain-profile "$NOTARY_PROFILE" --wait
  xcrun stapler staple dist/CoPi.dmg
  spctl --assess --type open --context context:primary-signature -v dist/CoPi.dmg
fi
echo "done: dist/CoPi.dmg ($(sed -n 's/^VERSION=\([^ ]*\).*/\1/p' build.sh))"
