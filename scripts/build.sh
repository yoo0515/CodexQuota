#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
VERSION="$(cat VERSION)"
mkdir -p .build/module-cache dist
export CLANG_MODULE_CACHE_PATH="$PWD/.build/module-cache"
ARCH="${ARCH:-universal}"
if [ "$ARCH" = universal ]; then ARCHES=(arm64 x86_64); else ARCHES=("$ARCH"); fi
for architecture in "${ARCHES[@]}"; do
  case "$architecture" in arm64|x86_64) ;; *) echo "Unsupported architecture" >&2; exit 1;; esac
  swift build -c release --disable-sandbox --arch "$architecture" \
    -Xswiftc -gnone -Xswiftc -file-prefix-map -Xswiftc "$PWD=." -Xcc -g0 -Xcc "-ffile-prefix-map=$PWD=."
  swiftc -O -target "$architecture-apple-macosx12.0" -module-cache-path "$CLANG_MODULE_CACHE_PATH" \
    -file-prefix-map "$PWD=." scripts/FollowCodex.swift -o ".build/FollowCodex-$architecture"
done
APP="$PWD/dist/CodexQuota.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Helpers" "$APP/Contents/Resources"
if [ "$ARCH" = universal ]; then
  lipo -create .build/arm64-apple-macosx/release/QuotaBar .build/x86_64-apple-macosx/release/QuotaBar -output "$APP/Contents/MacOS/QuotaBar"
  lipo -create .build/FollowCodex-arm64 .build/FollowCodex-x86_64 -output "$APP/Contents/Helpers/FollowCodex"
else
  cp ".build/$ARCH-apple-macosx/release/QuotaBar" "$APP/Contents/MacOS/QuotaBar"
  cp ".build/FollowCodex-$ARCH" "$APP/Contents/Helpers/FollowCodex"
fi
cp Info.plist "$APP/Contents/Info.plist"
cp Resources/AppIcon.icns LICENSE THIRD_PARTY_NOTICES.md "$APP/Contents/Resources/"
# Ad-hoc only, no account certificates or credentials needed.
codesign --force --sign - "$APP/Contents/Helpers/FollowCodex"
codesign --force --sign - "$APP"
codesign --verify --deep --strict "$APP"
printf 'Built CodexQuota %s (%s)\n' "$VERSION" "$ARCH"
