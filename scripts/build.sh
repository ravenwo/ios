#!/usr/bin/env bash
# Generates Raven.xcodeproj with XcodeGen and builds the iOS app.
#
# Usage: scripts/build.sh [simulator|device|test]
#   simulator  build for the iOS Simulator (default, needs no signing)
#   device     build a Release app for a device (needs a signing team in Xcode)
#   test       run the unit tests on the iOS Simulator (uses the newest
#              available iPhone simulator)

set -euo pipefail
cd "$(dirname "$0")/.."

if ! command -v xcodegen >/dev/null 2>&1; then
    echo "scripts/build.sh: XcodeGen is required. Install it with: brew install xcodegen" >&2
    exit 1
fi

xcodegen generate

mode="${1:-simulator}"
case "$mode" in
    simulator)
        xcodebuild -project Raven.xcodeproj -scheme Raven -configuration Debug \
            -destination 'generic/platform=iOS Simulator' build
        ;;
    device)
        xcodebuild -project Raven.xcodeproj -scheme Raven -configuration Release \
            -destination 'generic/platform=iOS' build
        ;;
    test)
        simulator="$(python3 scripts/simulator-udid.py)"
        xcodebuild -project Raven.xcodeproj -scheme Raven \
            -destination "platform=iOS Simulator,id=$simulator" test
        ;;
    *)
        echo "usage: $0 [simulator|device|test]" >&2
        exit 2
        ;;
esac
