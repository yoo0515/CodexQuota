#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
bash scripts/build.sh
VERSION="$(cat VERSION)"
ARCH="${ARCH:-universal}"
STAGING="$(mktemp -d "${TMPDIR:-/tmp}/codexquota-package.XXXXXX")"
trap 'rm -rf "$STAGING"' EXIT
mkdir -p release
cp -R dist/CodexQuota.app "$STAGING/"
ln -s /Applications "$STAGING/Applications"
cp docs/INSTALL.txt LICENSE THIRD_PARTY_NOTICES.md "$STAGING/"
hdiutil create -volname "CodexQuota $VERSION" -srcfolder "$STAGING" -ov -format UDZO "release/CodexQuota-$VERSION-$ARCH.dmg"
ditto -c -k --sequesterRsrc --keepParent dist/CodexQuota.app "release/CodexQuota-$VERSION-$ARCH.zip"
(cd release && shasum -a 256 "CodexQuota-$VERSION-$ARCH.dmg" "CodexQuota-$VERSION-$ARCH.zip" > SHA256SUMS.txt)
