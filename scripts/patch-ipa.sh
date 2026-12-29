#!/usr/bin/env bash
# Builds Raven for iOS: patches a decrypted Discord 358.0 IPA with the Raven loader
# and the bundled wasm plugins. Run on macOS with Xcode and Rust.
#
#   RAVEN_DIR    checkout of ravenwo/raven with the mobile crates (required)
#   IPA          decrypted Discord IPA (default: the 358.0 mirror)
#   IOS_LOADER   prebuilt libraven_loader.dylib (default: built here)
#   PLUGINS_DIR  directory of .wasm plugins (default: ravenwo/plugins v1.0.0 zip)
#   OUT          output IPA (default dist/Raven-iOS-358.0-unsigned.ipa)
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RAVEN_DIR="${RAVEN_DIR:?set RAVEN_DIR to a raven checkout with the mobile crates}"
OUT="${OUT:-$here/dist/Raven-iOS-358.0-unsigned.ipa}"
MIRROR="https://dl.redeem.saarland/ios/discord-358.0-125070.ipa"
MIRROR_SHA="3dc2d33a680757bc30d83033e97cc63b828155b755d892bf9a209b7e441a2cf8"
BUILD="$here/build"
rm -rf "$BUILD"
mkdir -p "$BUILD/plugins" "$(dirname "$OUT")"

if [ -z "${IOS_LOADER:-}" ]; then
  echo "Building the Raven iOS loader..."
  (cd "$RAVEN_DIR" && IPHONEOS_DEPLOYMENT_TARGET=16.0 cargo build --release --target aarch64-apple-ios -p raven-loader)
  IOS_LOADER="$RAVEN_DIR/target/aarch64-apple-ios/release/libraven_loader.dylib"
fi

echo "Building the patcher..."
(cd "$RAVEN_DIR" && cargo build --release -p raven-patcher)
PATCHER="$RAVEN_DIR/target/release/raven-patcher"

if [ -z "${IPA:-}" ]; then
  echo "Downloading Discord 358.0..."
  IPA="$BUILD/Discord-358.0.ipa"
  curl -fsSL -o "$IPA" "$MIRROR"
  if [ "$(shasum -a 256 "$IPA" | awk '{print $1}')" != "$MIRROR_SHA" ]; then
    echo "patch-ipa.sh: downloaded IPA failed its SHA-256 check" >&2
    exit 1
  fi
fi

if [ -n "${PLUGINS_DIR:-}" ]; then
  cp "$PLUGINS_DIR"/*.wasm "$BUILD/plugins/"
else
  echo "Downloading the bundled plugins..."
  zip="$BUILD/plugins.zip"
  curl -fsSL -o "$zip" "https://github.com/ravenwo/plugins/releases/download/v1.0.0/raven-plugins-wasm-v1.0.0.zip"
  unzip -q -o "$zip" -d "$BUILD/plugins"
  rm -f "$zip"
fi

pargs=()
for plugin in "$BUILD"/plugins/*.wasm; do
  pargs+=(--plugin "$plugin")
done

echo "Patching..."
"$PATCHER" --ipa "$IPA" --out "$OUT" --loader "$IOS_LOADER" "${pargs[@]}"
echo "Raven for iOS: $OUT"
