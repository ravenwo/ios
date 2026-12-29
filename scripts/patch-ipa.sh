#!/usr/bin/env bash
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
  (cd "$RAVEN_DIR" && IPHONEOS_DEPLOYMENT_TARGET=16.0 CARGO_TARGET_AARCH64_APPLE_IOS_RUSTFLAGS="-C link-arg=-Wl,-install_name,@rpath/libraven_loader.dylib" cargo build --release --target aarch64-apple-ios -p raven-loader)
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
  echo "Downloading the packed plugins from ravenwo/plugins v1.0.1..."
  zip="$BUILD/plugins.zip"
  curl -fsSL -o "$zip" "https://github.com/ravenwo/plugins/releases/download/v1.0.1/raven-plugins-wasm-v1.0.1.zip"
  unzip -q -o "$zip" -d "$BUILD/plugins"
  rm -f "$zip"
fi

python3 - "$BUILD/plugins" <<'CHECK'
import sys
from pathlib import Path
files = sorted(Path(sys.argv[1]).glob("*.wasm"))
if not files:
    raise SystemExit("patch-ipa.sh: no .wasm plugins found")
magic = bytes([0, 97, 115, 109, 13, 0, 1, 0])
for path in files:
    with path.open("rb") as handle:
        if handle.read(8) != magic:
            raise SystemExit(f"patch-ipa.sh: {path.name} is not a WebAssembly component")
print(f"Using {len(files)} packed WebAssembly plugins")
CHECK

pargs=()
for plugin in "$BUILD"/plugins/*.wasm; do
  pargs+=(--plugin "$plugin")
done

echo "Patching..."
"$PATCHER" --ipa "$IPA" --out "$OUT" --loader "$IOS_LOADER" "${pargs[@]}"
echo "Raven for iOS: $OUT"
