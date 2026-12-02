# Copy Full Path

A **Copy Full Path** item right in Finder's main right-click menu, not hidden under Quick Actions or Services.

<img src="docs/menu.png" width="244" alt="Finder's right-click menu with Copy Full Path at the top level, below Quick Actions">

- Right-click one or more files or folders: their full paths go to the clipboard, one per line.
- Right-click empty space in a Finder window: you get that folder's path.
- Works on every disk, including external drives and network shares.

It's a small Finder Sync extension. It runs only when Finder asks for the menu, has no network access, and stores nothing.

## Install

1. Download `CopyFullPath-<version>-macos-universal.zip` from [Releases](https://github.com/7oolguy/CopyFullPath/releases), unzip it, and move **CopyFullPath.app** to **Applications**.
2. Open it once. It isn't notarized yet, so macOS blocks the first launch: go to **System Settings → Privacy & Security → Open Anyway**.
3. The app opens the extensions settings. Under **Added Extensions**, tick **Copy Full Path**. On older macOS, it's under **Privacy & Security → Extensions → Finder**.
4. If the item doesn't show yet, restart Finder: `killall Finder`.

Requires macOS 13 or later. One universal build runs natively on Apple Silicon and Intel Macs.

## Build from source

Needs Xcode (or its command-line tools with the macOS SDK). No Xcode project: `build.sh` compiles with `swiftc` and signs ad-hoc.

```bash
git clone https://github.com/7oolguy/CopyFullPath.git && cd CopyFullPath
./build.sh install    # build, copy to /Applications, enable the extension, restart Finder
./build.sh release    # build a zip + .sha256 in build/ for a GitHub Release
```

Ad-hoc builds get a new signature each time, so after rebuilding you may need to tick the extension again.

To sign with your own certificate: `IDENTITY="Your Identity" ./build.sh install`.

## Uninstall

Untick the extension in System Settings, then delete `/Applications/CopyFullPath.app`.

## License

MIT
