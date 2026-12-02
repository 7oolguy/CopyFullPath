#!/bin/zsh
# Builds CopyFullPath.app (host + Finder Sync appex) without an Xcode project.
# Usage: ./build.sh [install|release]
#   install: copy to /Applications and enable the extension.
#   release: zip + .sha256 in build/, ready to attach to a GitHub Release.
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
  pluginkit -e use -i io.github.7oolguy.copyfullpath.ext
  killall Finder || true
  pluginkit -m -v -i io.github.7oolguy.copyfullpath.ext
fi

if [[ "${1:-}" == release ]]; then
  VERSION=$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" App/Info.plist)
  ZIP=CopyFullPath-$VERSION-macos-arm64.zip
  # ditto keeps the bundle's signature and extended attributes intact (plain zip can break them).
  (cd build && ditto -c -k --keepParent CopyFullPath.app $ZIP && shasum -a 256 $ZIP > $ZIP.sha256)
  cat build/$ZIP.sha256; ls -lh build/$ZIP
fi
