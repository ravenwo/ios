import XCTest
@testable import Raven

final class CatalogTests: XCTestCase {
    func testThemeIndexDecoding() throws {
        let json = """
        {"schema":1,"themes":[{"id":"amethyst","name":"Amethyst","description":"A deep purple theme","author":"Raven","version":"1.0.0","mode":"dark","file":"amethyst.theme.css","url":"https://raw.githubusercontent.com/ravenwo/themes/main/themes/amethyst.theme.css","sha256":"abc","colors":{"bg":"#0a0714","side":"#140e24","card":"#1d1433","accent":"#a020fc","text":"#ede9fe","muted":"#a79fc4"}}]}
        """
        let index = try JSONDecoder().decode(ThemeIndex.self, from: Data(json.utf8))
        XCTAssertEqual(index.schema, 1)
        XCTAssertEqual(index.themes.count, 1)
        let theme = try XCTUnwrap(index.themes.first)
        XCTAssertEqual(theme.name, "Amethyst")
        XCTAssertEqual(theme.swatches.accent, "#a020fc")
        XCTAssertEqual(theme.displayAuthor, "Raven")

        // Missing optional fields fall back to the defaults.
        let sparse = try JSONDecoder().decode(
            ThemeSummary.self,
            from: Data(#"{"id":"x","name":"X","url":"https://example.com/x.theme.css"}"#.utf8)
        )
        XCTAssertEqual(sparse.swatches, ThemeSwatches.ravenDefault)
        XCTAssertEqual(sparse.displayAuthor, "Raven")
        XCTAssertEqual(sparse.detail, "A theme for Raven.")
    }

    func testPluginCatalogDecoding() throws {
        let json = """
        {"schemaVersion":1,"plugins":[{"id":"call-timer","description":"Shows your active voice connection duration","version":"0.1.0","author":"Raven","permissions":[],"platforms":["desktop"],"enabledByDefault":true},{"id":"silent-typing","description":"Suppresses typing","version":"0.1.0","platforms":["desktop","mobile"]}]}
        """
        let catalog = try JSONDecoder().decode(PluginCatalog.self, from: Data(json.utf8))
        XCTAssertEqual(catalog.schemaVersion, 1)
        XCTAssertEqual(catalog.plugins.count, 2)
        XCTAssertEqual(catalog.plugins[0].displayName, "Call Timer")
        XCTAssertEqual(catalog.plugins[0].platformList, ["desktop"])
        XCTAssertEqual(catalog.plugins[1].displayName, "Silent Typing")
        XCTAssertEqual(catalog.plugins[1].platformList, ["desktop", "mobile"])
        XCTAssertNil(catalog.plugins[1].enabledByDefault)
    }

    func testReleaseDecodingAndAssetKinds() throws {
        let json = """
        {"tag_name":"v0.3.7","name":"Raven 0.3.7","published_at":"2026-12-28T10:00:00Z","html_url":"https://github.com/ravenwo/raven/releases/tag/v0.3.7","assets":[
          {"name":"RavenInstaller.exe","size":1048576,"browser_download_url":"https://github.com/ravenwo/raven/releases/download/v0.3.7/RavenInstaller.exe","content_type":"application/octet-stream"},
          {"name":"Raven.dmg","size":5242880,"browser_download_url":"https://github.com/ravenwo/raven/releases/download/v0.3.7/Raven.dmg"},
          {"name":"raven-web-chrome.zip","size":38000,"browser_download_url":"https://github.com/ravenwo/raven/releases/download/v0.3.7/raven-web-chrome.zip"},
          {"name":"raven-web-firefox.zip","size":38000,"browser_download_url":"https://github.com/ravenwo/raven/releases/download/v0.3.7/raven-web-firefox.zip"},
          {"name":"libraven_loader-macos-arm64.dylib","size":900000,"browser_download_url":"https://github.com/ravenwo/raven/releases/download/v0.3.7/libraven_loader-macos-arm64.dylib"},
          {"name":"raven-macos.sh","size":12000,"browser_download_url":"https://github.com/ravenwo/raven/releases/download/v0.3.7/raven-macos.sh"},
          {"name":"liquid-glass.theme.css","size":3000,"browser_download_url":"https://github.com/ravenwo/raven/releases/download/v0.3.7/liquid-glass.theme.css"}
        ]}
        """
        let release = try JSONDecoder().decode(ReleaseInfo.self, from: Data(json.utf8))
        XCTAssertEqual(release.version, "0.3.7")
        XCTAssertNotNil(release.publishedDate)
        XCTAssertEqual(release.assets(of: .windowsInstaller).count, 1)
        XCTAssertEqual(release.assets(of: .macDiskImage).first?.kind.title, "Raven for macOS")
        XCTAssertEqual(release.assets(of: .browserExtensionChrome).count, 1)
        XCTAssertEqual(release.assets(of: .browserExtensionFirefox).count, 1)
        XCTAssertEqual(release.assets(of: .theme).count, 1)
        XCTAssertEqual(
            Set(release.otherAssets.map(\.name)),
            ["libraven_loader-macos-arm64.dylib", "raven-macos.sh"]
        )
    }

    func testAssetKindNames() {
        XCTAssertEqual(AssetKind(name: "RavenInstaller.exe"), .windowsInstaller)
        XCTAssertEqual(AssetKind(name: "RAVEN.DMG"), .macDiskImage)
        XCTAssertEqual(AssetKind(name: "raven-web-chrome.zip"), .browserExtensionChrome)
        XCTAssertEqual(AssetKind(name: "raven-web-firefox.zip"), .browserExtensionFirefox)
        XCTAssertEqual(AssetKind(name: "libraven_loader-macos-x86_64.dylib"), .macLoader)
        XCTAssertEqual(AssetKind(name: "raven-macos.sh"), .macInstaller)
        XCTAssertEqual(AssetKind(name: "liquid-glass.theme.css"), .theme)
        XCTAssertEqual(AssetKind(name: "something-else.bin"), .other)
    }

    func testLiquidGlassConstants() {
        XCTAssertEqual(LiquidGlass.id, "liquid-glass")
        XCTAssertEqual(LiquidGlass.name, "Liquid Glass")
        XCTAssertTrue(LiquidGlass.themeURL.absoluteString.hasSuffix("/themes/liquid-glass.theme.css"))
        XCTAssertEqual(LiquidGlass.dark.accent, "#0a84ff")
        XCTAssertEqual(LiquidGlass.light.accent, "#007aff")
    }
}
