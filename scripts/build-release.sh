#!/usr/bin/env bash
# Build Release LiDDY.app and zip it for distribution.
# No Apple Developer ID required (ad-hoc signed; Gatekeeper bypass needed on install).

set -euo pipefail

cd "$(dirname "$0")/.."

VERSION="$(grep -E "MARKETING_VERSION:" project.yml | head -1 | awk '{print $2}' | tr -d '"')"
if [[ -z "$VERSION" ]]; then
  echo "Could not read MARKETING_VERSION from project.yml"
  exit 1
fi

DIST="$PWD/dist"
ARCHIVE="$DIST/LiDDY.xcarchive"
EXPORT="$DIST/export"

rm -rf "$DIST"
mkdir -p "$DIST"

xcodegen generate

xcodebuild \
  -project LiDDY.xcodeproj \
  -scheme LiDDY \
  -configuration Release \
  -destination 'platform=macOS' \
  -archivePath "$ARCHIVE" \
  CODE_SIGNING_ALLOWED=NO \
  archive

# Pull the .app out of the archive (ad-hoc signed, no Developer ID required).
mkdir -p "$EXPORT"
cp -R "$ARCHIVE/Products/Applications/LiDDY.app" "$EXPORT/LiDDY.app"

# Strip any DerivedData-style debug stubs.
rm -f "$EXPORT/LiDDY.app/Contents/MacOS/__preview.dylib"
rm -f "$EXPORT/LiDDY.app/Contents/MacOS/LiDDY.debug.dylib"
rm -rf "$EXPORT/LiDDY.app/Contents/Frameworks" 2>/dev/null || true

# Mark install-helper.sh executable inside the bundle (xcodegen copies bit but
# Resources phase sometimes drops the exec bit on shell scripts).
chmod 755 "$EXPORT/LiDDY.app/Contents/Resources/install-helper.sh" || true

ZIP="$DIST/LiDDY-v${VERSION}.zip"
( cd "$EXPORT" && /usr/bin/ditto -c -k --sequesterRsrc --keepParent LiDDY.app "$ZIP" )

SHA="$(shasum -a 256 "$ZIP" | awk '{print $1}')"

echo
echo "Built: $ZIP"
echo "SHA-256: $SHA"
echo
echo "Cask formula values:"
echo "  version \"$VERSION\""
echo "  sha256 \"$SHA\""
