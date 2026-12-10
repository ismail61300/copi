# CoPi

A small, free, open-source clipboard manager for the Mac menu bar. It keeps what you copy (text, links,
images and files) and lets you copy it again with one click. No account, no tracking, no third-party code.

## Features

- Menu bar panel with a grid of recent copies: Quick Look previews for files and images, a name under each.
- Search, arrow-key navigation, Return to copy again, ⌘⌫ to delete, Esc to close.
- Global show/hide shortcut (Settings → Global Shortcut).
- Keeps up to 200 items. Passwords from password managers (concealed or transient pasteboard types) are
  never saved.
- Pause recording, clear history, start at login, 11 languages.

Requires macOS 14 or later.

## Privacy

History is stored only on your Mac, in `~/Library/Application Support/Copi/history.json`. CoPi makes no
network requests.

## Build

No Xcode project: a Swift package plus a build script.

```sh
./build.sh       # builds, runs the self-checks, writes CoPi.app (ad-hoc signed)
open CoPi.app
```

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
Sources/Copi/Strings.swift      UI text in 11 languages
scripts/icon.swift              app icon
```

## Issues

Bugs and ideas: [GitHub Issues](https://github.com/ismail61300/copi/issues).

## License

[MIT](LICENSE)

CoPi is an independent, free, non-commercial open-source project. It is not affiliated with, or endorsed by,
any company or product with a similar name. All product names mentioned belong to their owners.
