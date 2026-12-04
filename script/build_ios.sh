#!/usr/bin/env bash
set -euo pipefail

# Generates the iOS project from iOS/project.yml and builds the simulator app into iOS/build.
#
# Usage: script/build_ios.sh
# Env:   CONFIGURATION  "Debug" (default) or "Release"
# Requires: XcodeGen (brew install xcodegen).

CONFIGURATION="${CONFIGURATION:-Debug}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
IOS_DIR="$ROOT_DIR/iOS"

echo "==> xcodegen"
(cd "$IOS_DIR" && xcodegen)

BUILD_ARGS=(
  -project "$IOS_DIR/OpenUsageMobile.xcodeproj"
  -scheme OpenUsageMobile
  -sdk iphonesimulator
  -configuration "$CONFIGURATION"
  -derivedDataPath "$IOS_DIR/build"
)

echo "==> xcodebuild ($CONFIGURATION)"
xcodebuild "${BUILD_ARGS[@]}" build

echo "==> $IOS_DIR/build/Build/Products/$CONFIGURATION-iphonesimulator/OpenUsageMobile.app"
