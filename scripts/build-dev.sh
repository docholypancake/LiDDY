#!/usr/bin/env bash
# Build LiDDY.app + helper into ./build for local testing.
set -euo pipefail

cd "$(dirname "$0")/.."

xcodegen generate

xcodebuild \
  -project LiDDY.xcodeproj \
  -scheme LiDDY \
  -configuration Debug \
  -destination 'platform=macOS' \
  CODE_SIGNING_ALLOWED=NO \
  CONFIGURATION_BUILD_DIR="$PWD/build" \
  build

echo
echo "Built at: $PWD/build/LiDDY.app"
echo "Helper:   $PWD/build/LiDDY.app/Contents/MacOS/com.liddy.HelperDaemon"
echo "Plist:    $PWD/build/LiDDY.app/Contents/Library/LaunchDaemons/com.liddy.HelperDaemon.plist"
echo
echo "Next: sudo scripts/dev-install-helper.sh install"
