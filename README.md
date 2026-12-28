# Raven for iOS

Raven for iOS is the companion app for [Raven](https://github.com/ravenwo/raven),
the open-source client modification for Discord Phoenix. It shows the latest
release and its downloads, the Theme Catalog, and the bundled plugin catalog,
with a Liquid Glass interface that follows Apple's Liquid Glass design and the
system's dark or light appearance.

This repository is the home of Raven for iOS. It is part of the [Raven](https://github.com/ravenwo/raven) org.

## Features

- **Get Raven** — the latest release from GitHub with its downloads: the Windows installer, `Raven.dmg` for macOS, the Raven Web browser extension for Chrome and Firefox, the Liquid Glass theme, and the other release files. Tap a row to download it.
- **Themes** — the Liquid Glass theme previewed in dark and light mode, then the themes from [`ravenwo/themes`](https://github.com/ravenwo/themes). Each theme has a mock chat preview painted with its colors, its color swatches, and buttons to copy its URL or download it.
- **Plugins** — the bundled plugin catalog from [`plugins/catalog.json`](https://github.com/ravenwo/raven/blob/main/plugins/catalog.json) with search by name or description and Desktop/Mobile tags.
- **About** — links to Raven's GitHub, the catalogs and the Discord, plus a note on the Liquid Glass design.

## Liquid Glass design

The interface uses Apple's Liquid Glass language:

- A soft, multi-color backdrop (blue, violet, teal over deep navy in dark mode, a cool sky-tinted white in light mode) that the glass floats over.
- Translucent cards with a bright hairline edge (`LinearGradient` stroke), a top sheen and a soft shadow.
- On **iOS 26 and later**, built with Xcode 26 (Swift 6.2 or newer), every card is drawn with the system's own Liquid Glass effect: `.glassEffect(.regular.interactive(), in:)`. On iOS 17 to 25, and on builds made with Xcode 16, the same cards use frosted `.ultraThinMaterial` with the same edges, sheen and shadow.
- Large, continuous corner radii, capsule buttons and pills, and the system tab bar (which uses Liquid Glass on iOS 26).
- The app's own palette matches the Liquid Glass theme in [`themes/liquid-glass.theme.css`](https://github.com/ravenwo/themes/blob/main/themes/liquid-glass.theme.css): `#081222`/`#0c1a30`/`#16294a` with the `#0a84ff` accent in dark mode, and `#e9f1ff`/`#f4f8ff`/`#ffffff` with `#007aff` in light mode.

## Requirements

- macOS with Xcode 16 or later (Xcode 26 adds the native Liquid Glass effect on iOS 26 and later)
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`)
- iOS 17.0 or later on the device

## Build and run

`project.yml` is the source of truth for the Xcode project; `Raven.xcodeproj` is
generated and not committed.

```sh
xcodegen generate
open Raven.xcodeproj        # choose a simulator or your team, then Run
```

Or from the command line:

```sh
bash scripts/build.sh            # build for the iOS Simulator (no signing needed)
bash scripts/build.sh test       # run the unit tests on the iOS Simulator
bash scripts/build.sh device     # Release build for a device (needs a signing team)
```

Use `bash` (or `chmod +x scripts/build.sh` once) if Git did not keep the script executable.

For a device build, set your team in Xcode's Signing & Capabilities tab (or add
`DEVELOPMENT_TEAM` to `project.yml`) once.

The app icon is drawn by `scripts/make-icon.mjs` into
`Raven/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png`; run
`node scripts/make-icon.mjs` after changing the drawing.

## GitHub Actions and the IPA

`.github/workflows/ios.yml` (the **Build iOS** workflow) runs on every push and
pull request. It builds the app, runs the unit tests on the iOS Simulator, and
keeps the IPA as the `raven-ios-ipa` workflow artifact.

The workflow builds an **unsigned IPA** on GitHub's macOS 26 runner with the
runner's default Xcode (Xcode 26.6 at the time of writing). GitHub runners
have no Apple signing certificate, so the IPA is not signed.

- **Tag a release:** push a `v*` tag that matches `MARKETING_VERSION` in
  `project.yml` (for example `v0.3.8`). The workflow builds
  `raven-ios-v0.3.8-unsigned.ipa` and attaches it, with the source archive
  `raven-ios-v0.3.8.zip`, to the GitHub release for the tag. It creates the
  release when it does not exist yet.
- **Add the IPA to an existing release:** open **Actions → Build iOS → Run
  workflow** and enter the tag of a release that already exists (for example
  `v0.3.7`). The workflow uploads `raven-ios-v0.3.7-unsigned.ipa` to that
  release. The tag must start with `v` and match `MARKETING_VERSION`.

To build the same IPA on your Mac, run `bash scripts/build-ipa.sh`. It writes
`dist/raven-ios-v<version>-unsigned.ipa`.

### Install the unsigned IPA

The IPA is not signed, so iOS does not install it as it is. Sign it with your
Apple ID first, for example with [AltStore](https://altstore.io) or
[Sideloadly](https://sideloadly.io): add the IPA and your Apple ID, and the
tool signs the app and installs it. A free Apple ID must refresh the app
every 7 days. A signed IPA for the App Store or TestFlight needs an Apple
Developer account and a build with your team in Xcode.

## Data sources

The app reads the same public files as Raven itself:

| What | URL |
| :--- | :--- |
| Theme Catalog | `https://raw.githubusercontent.com/ravenwo/themes/main/index.json` |
| Plugin Catalog | `https://raw.githubusercontent.com/ravenwo/raven/main/plugins/catalog.json` |
| Latest release | `https://api.github.com/repos/ravenwo/raven/releases/latest` |
| Liquid Glass theme | `https://raw.githubusercontent.com/ravenwo/themes/main/themes/liquid-glass.theme.css` |

Downloads open in Safari from the GitHub release asset links. The theme and
plugin lists load over HTTPS and stay usable offline once loaded; pull to
refresh loads them again.

## Layout

| Path | Description |
| :--- | :--- |
| `project.yml` | XcodeGen project definition (`Raven` app target, `RavenTests` unit tests) |
| `Raven/App/` | `RavenApp` entry point and `AppModel` (catalog, plugins, release loading) |
| `Raven/Models/Catalog.swift` | Theme, plugin and release models, asset classification, Liquid Glass constants |
| `Raven/Services/RavenAPI.swift` | Fetches the catalogs and the latest release |
| `Raven/Design/LiquidGlass.swift` | `glassCard` modifier: native `.glassEffect` on iOS 26+, frosted glass fallback |
| `Raven/Design/Palette.swift` | Liquid Glass colors, `Color(hex:)` and the `LiquidBackground` view |
| `Raven/Views/` | Home (downloads), Themes, Plugins, About, and shared glass components |
| `Raven/Resources/Assets.xcassets/` | App icon and accent color |
| `RavenTests/CatalogTests.swift` | Unit tests for catalog decoding and asset classification |
| `scripts/build.sh`, `scripts/build-ipa.sh`, `scripts/simulator-udid.py`, `scripts/make-icon.mjs` | Build helper, unsigned IPA builder, simulator picker, and app icon generator |
| `.github/workflows/ios.yml` | GitHub Actions: builds the app, runs the tests, publishes the unsigned IPA |

## Notes

- The app is a companion for Raven on Discord Phoenix; it does not connect to your Discord account or change Discord on the phone.
- Raven is not affiliated with Discord Inc. Licensed under EUPL-1.2.
