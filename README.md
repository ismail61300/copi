# CoPi

A small, free, open-source clipboard manager for the Mac menu bar. It keeps what you copy (text, links,
images and files) and lets you copy it again with one click. No account, no tracking, no third-party code.

## Features

- Menu bar panel with a grid of recent copies: Quick Look previews for files and images, a name under each.
- Search, arrow-key navigation, Return to copy again, ⌘⌫ to delete, Esc to close.
- Optional paste after choosing: the item goes straight into the app you were using (needs Accessibility
  permission).
- Text keeps its formatting (RTF, HTML); several files copied at once show as a fan of previews.
- Pin items to keep them on top. Global show/hide shortcut (Settings).
- Keeps up to 200 items by default (50–1000 in Settings; pinned items stay on top and outside the
  limit). Passwords from password managers (concealed or transient pasteboard types) are never saved,
  nor are copies made in apps you ignore.
- Pause recording, clear history, start at login, theme and accent color, first-launch tour, 11 languages.

Requires macOS 14 or later.

## Install

Download `CoPi.dmg` from the [latest release](https://github.com/ismail61300/copi/releases/latest) and drag
CoPi to Applications. Releases are signed with a Developer ID certificate and notarized by Apple.

## Privacy

History is stored only on your Mac, in `~/Library/Application Support/Copi/` (`history.json`, with images
and formatting in `blobs/`), readable only by your user account. Its only network
request is the optional update check (Settings → Updates): one HTTPS call to the GitHub releases API, when you
press *Check Now* or, if you turned it on, once a day. An update is installed only when you press *Install and
Restart*, and only if it is signed by the same developer.

On macOS 15.4 and later the system can ask before, or block, apps that read the clipboard in the background
(Privacy & Security → Paste from Other Apps). If CoPi is set to *Ask* or *Deny* there, it shows a warning with
a link to that setting; set it to *Allow*.

## Build

No Xcode project: a Swift package plus a build script.

```sh
./build.sh       # builds, runs the self-checks, writes CoPi.app (ad-hoc signed)
open CoPi.app
```

`scripts/release.sh` builds, signs with the first "Developer ID Application" identity in the keychain,
writes `dist/CoPi.dmg` and notarizes it if the notarytool profile `$NOTARY_PROFILE` (default
`soundpath-notary`) exists. Bump `VERSION` in `build.sh` before each release; the tag is `v<VERSION>`.

The app icon is drawn by `scripts/icon.swift` during the build.

## Translations

All UI text lives in `Sources/Copi/Strings.swift` (en, zh-Hans, hi, es, ar, fr, bn, pt, ru, id, tr).
English is the reference; the build fails if a key is missing in any language. Most non-English strings
are machine translated: corrections by native speakers are very welcome.

## Layout

```
Sources/Copi/Clipboard.swift    pasteboard polling, history, persistence
Sources/Copi/HistoryView.swift  menu bar panel
Sources/Copi/CopiApp.swift      app entry, status item, panel, windows
Sources/Copi/Windows.swift      Settings and About
Sources/Copi/Shortcut.swift     global hot key and shortcut recorder
Sources/Copi/UpdateChecker.swift  GitHub release check and in-place update
Sources/Copi/Strings.swift      UI text in 11 languages
scripts/icon.swift              app icon
```

## Issues

Bugs and ideas: [GitHub Issues](https://github.com/ismail61300/copi/issues).

## License

[MIT](LICENSE)

CoPi is an independent, free, non-commercial open-source project. It is not affiliated with, or endorsed by,
any company or product with a similar name. All product names mentioned belong to their owners.
