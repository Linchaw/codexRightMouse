# codexRightMouse

`codexRightMouse` is a small macOS Finder Sync extension that adds Finder context menu actions:

- `Open in iTerm2`: open the current Finder directory in iTerm2.
- `复制当前路径`: copy the current Finder directory path to the clipboard.

## Behavior

- Right-clicking empty space in a Finder window uses that Finder window's current directory.
- Right-clicking a folder uses that folder path.
- Right-clicking a file uses the file's parent directory.

## Requirements

- macOS 13 or later
- Xcode
- iTerm2 installed at `/Applications/iTerm.app`

## Build

```sh
xcodebuild \
  -project OpenItermFinder.xcodeproj \
  -target OpenItermFinder \
  -configuration Release \
  SYMROOT="$PWD/build" \
  build
```

The app bundle will be generated at:

```text
build/Release/codexRightMouse.app
```

## Install Locally

```sh
ditto build/Release/codexRightMouse.app /Applications/codexRightMouse.app
pluginkit -a /Applications/codexRightMouse.app/Contents/PlugIns/codexRightMouseExtension.appex
pluginkit -e use -i com.codex.codexRightMouse.FinderExtension
killall Finder
```

If the menu does not appear immediately, open System Settings and check Finder Extensions, or restart Finder again.

## Notes

Some internal Xcode target names still use the original `OpenItermFinder` name, but the built app, bundle identifiers, and Finder extension display name use `codexRightMouse`.
