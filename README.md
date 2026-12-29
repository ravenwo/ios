# Raven for iOS

Raven for iOS is **Discord for iPhone and iPad, patched to run [Raven](https://github.com/ravenwo/raven)**
inside it: a decrypted Discord Phoenix build with the Raven loader, the bundled Raven plugins, and
Raven's CSS themes (including Liquid Glass). It is not a separate chat app: it is the official
Discord iOS build with Raven added, as an unsigned IPA you sideload and sign with your own tool.

## Releases

The `iOS` workflow (`.github/workflows/ios.yml`) builds the IPA on a macOS runner: it adds the
`aarch64-apple-ios` Rust target, builds `libraven_loader.dylib` and `raven-patcher` from
`ravenwo/raven`, patches the decrypted Discord 358.0 IPA and attaches
`Raven-iOS-358.0-unsigned.ipa` to the release for the pushed `v*` tag. Run it from the Actions tab
with **Run workflow** to build the IPA without a release.

The latest IPA is on [Releases](../../releases/latest). It is unsigned: sideload it with AltStore,
Sideloadly or TrollStore, and your signing tool signs it with your own Apple ID or certificate.

## Build

```sh
export RAVEN_DIR=/path/to/raven   # checkout with crates/raven-runtime-mobile
scripts/patch-ipa.sh              # writes dist/Raven-iOS-358.0-unsigned.ipa
```

By default the script downloads the decrypted Discord 358.0 IPA from `dl.redeem.saarland` and checks
its SHA-256 (`3dc2d33a...`). Set `IPA=/path/to/Discord.ipa` to patch your own decrypted copy,
`IOS_LOADER=/path/to/libraven_loader.dylib` to reuse a built loader, and `PLUGINS_DIR` to use local
packed `.wasm` plugins instead of the `ravenwo/plugins` v1.0.1 release.

## Install

After Discord opens, turn on plugins and themes in **Settings -> Raven**.

The patched IPA contains:

- `Frameworks/libraven_loader.dylib`: the Raven loader, added to the app's executable.
- `Frameworks/libplm.plugins.so`: the packed plugins from `ravenwo/plugins` v1.0.1. The plugin scripts
  check that each `.wasm` is a WebAssembly component; raw cargo modules do not load.
- Discord's access gate and build expiry patched open.

Discord 358.0 is the IPA the iOS locators were checked against. Liquid Glass ships with the app:
open **Settings -> Raven -> Themes** and turn on **Liquid Glass**, or install a theme from the
**Theme Catalog** (the themes from `ravenwo/themes` tagged for mobile). Raven checks each plugin's
platform label, so desktop-only plugins are listed as unsupported instead of failing to load, and
custom Raven badge icons load their art from the Raven repository.
