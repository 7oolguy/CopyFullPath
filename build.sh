#!/bin/zsh
# Builds CopyFullPath.app (host + Finder Sync appex) without an Xcode project.
# Usage: ./build.sh [install]   -> "install" copies to /Applications and enables the extension.
set -euo pipefail
cd "${0:A:h}"
IDENTITY="${IDENTITY:--}"   # "-" = ad-hoc (free, local only); override with a codesigning identity name
TARGET=arm64-apple-macos13.0
APP=build/CopyFullPath.app
EXT=$APP/Contents/PlugIns/CopyFullPathExt.appex

rm -rf build && mkdir -p $APP/Contents/MacOS $EXT/Contents/MacOS

# Extension: no main(); NSExtensionMain bootstraps it and instantiates the principal class.
swiftc -O -target $TARGET -swift-version 5 -parse-as-library -application-extension \
  -module-name CopyFullPathExt -framework FinderSync \
  -Xlinker -e -Xlinker _NSExtensionMain \
  Ext/FinderSync.swift -o $EXT/Contents/MacOS/CopyFullPathExt
cp Ext/Info.plist $EXT/Contents/

swiftc -O -target $TARGET -module-name CopyFullPath App/main.swift -o $APP/Contents/MacOS/CopyFullPath
cp App/Info.plist $APP/Contents/

# Sign inside-out: appex first (with sandbox entitlement), then the host.
codesign -f -s "$IDENTITY" --entitlements Ext/Ext.entitlements $EXT
codesign -f -s "$IDENTITY" $APP
codesign --verify --deep --strict $APP && echo "built $APP"

if [[ "${1:-}" == install ]]; then
  rm -rf /Applications/CopyFullPath.app
  cp -R $APP /Applications/
  # Each ad-hoc build has a new cdhash; LaunchServices must re-index before pluginkit sees it.
  /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f -R /Applications/CopyFullPath.app
  pluginkit -a /Applications/CopyFullPath.app/Contents/PlugIns/CopyFullPathExt.appex
  sleep 2
  pluginkit -e use -i local.copyfullpath.app.ext
  killall Finder || true
  pluginkit -m -v -i local.copyfullpath.app.ext
fi
