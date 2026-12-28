#!/usr/bin/env bash
# Builds an unsigned Raven.ipa for iOS devices.
#
# Usage: scripts/build-ipa.sh [output-directory]   (default: dist)
#
# The IPA is not signed, because the build has no Apple signing certificate.
# Sign it with your Apple ID before you install it on a device, for example
# with AltStore or Sideloadly. Needs macOS with Xcode 16 or later and XcodeGen
# (brew install xcodegen).

set -euo pipefail
cd "$(dirname "$0")/.."

if ! command -v xcodegen >/dev/null 2>&1; then
    echo "scripts/build-ipa.sh: XcodeGen is required. Install it with: brew install xcodegen" >&2
    exit 1
fi

out="${1:-dist}"
mkdir -p "$out"
out="$(cd "$out" && pwd)"
work="${TMPDIR:-/tmp}/raven-ipa-build"
rm -rf "$work"
mkdir -p "$work"

xcodegen generate
xcodebuild archive \
    -project Raven.xcodeproj -scheme Raven -configuration Release \
    -destination 'generic/platform=iOS' \
    -archivePath "$work/Raven.xcarchive" \
    -derivedDataPath "$work/DerivedData" \
    CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" CODE_SIGN_ENTITLEMENTS=""

app="$work/Raven.xcarchive/Products/Applications/Raven.app"
if [ ! -d "$app" ]; then
    echo "scripts/build-ipa.sh: the archive has no Raven.app" >&2
    exit 1
fi

version=$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" "$app/Info.plist")
build=$(/usr/libexec/PlistBuddy -c "Print :CFBundleVersion" "$app/Info.plist")
minimum=$(/usr/libexec/PlistBuddy -c "Print :MinimumOSVersion" "$app/Info.plist")

stage="$work/ipa"
mkdir -p "$stage/Payload"
cp -R "$app" "$stage/Payload/Raven.app"
ipa="$out/raven-ios-v${version}-unsigned.ipa"
rm -f "$ipa"
(cd "$stage" && zip -qry "$ipa" Payload)

listing=$(unzip -l "$ipa")
if ! printf '%s\n' "$listing" | grep -q "Payload/Raven.app/Raven$" || ! printf '%s\n' "$listing" | grep -q "Payload/Raven.app/Info.plist$"; then
    echo "scripts/build-ipa.sh: the IPA is missing Raven.app files" >&2
    exit 1
fi

echo "Built $ipa"
echo "  version $version ($build), minimum iOS $minimum, unsigned"
ls -lh "$ipa"
