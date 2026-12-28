import Foundation

// MARK: - Theme catalog (ravenwo/themes/index.json)

/// One theme in Raven's Theme Catalog.
struct ThemeSummary: Codable, Identifiable, Hashable {
    struct Colors: Codable, Hashable {
        let bg: String?
        let side: String?
        let card: String?
        let accent: String?
        let text: String?
        let muted: String?
    }

    let id: String
    let name: String
    let description: String?
    let author: String?
    let version: String?
    let mode: String?
    let file: String?
    let url: String
    let sha256: String?
    let colors: Colors?

    var displayAuthor: String {
        guard let author, !author.isEmpty else { return "Raven" }
        return author
    }

    var detail: String {
        guard let description, !description.isEmpty else { return "A theme for Raven." }
        return description
    }

    var swatches: ThemeSwatches {
        let fallback = ThemeSwatches.ravenDefault
        guard let colors else { return fallback }
        return ThemeSwatches(
            bg: colors.bg ?? fallback.bg,
            side: colors.side ?? fallback.side,
            card: colors.card ?? fallback.card,
            accent: colors.accent ?? fallback.accent,
            text: colors.text ?? fallback.text,
            muted: colors.muted ?? fallback.muted
        )
    }
}

struct ThemeIndex: Codable {
    let schema: Int
    let themes: [ThemeSummary]
}

/// Six colors that draw a theme's preview card.
struct ThemeSwatches: Hashable {
    let bg: String
    let side: String
    let card: String
    let accent: String
    let text: String
    let muted: String

    static let ravenDefault = ThemeSwatches(
        bg: "#16181d", side: "#121419", card: "#1d2027",
        accent: "#4c8dff", text: "#e6e9ef", muted: "#9aa3b2"
    )
}

// MARK: - Liquid Glass (themes/liquid-glass.theme.css)

/// The Liquid Glass theme, shown first in the gallery and listed in the Theme Catalog.
enum LiquidGlass {
    static let id = "liquid-glass"
    static let name = "Liquid Glass"
    static let author = "Raven"
    static let version = "1.0.0"
    static let summary = "Translucent, rounded glass surfaces that follow Apple's Liquid Glass look in dark and light mode."
    static let themeURL = URL(string: "https://raw.githubusercontent.com/ravenwo/themes/main/themes/liquid-glass.theme.css")!
    static let sourceURL = URL(string: "https://github.com/ravenwo/themes/blob/main/themes/liquid-glass.theme.css")!

    static let dark = ThemeSwatches(
        bg: "#081222", side: "#0c1a30", card: "#16294a",
        accent: "#0a84ff", text: "#f2f7ff", muted: "#9db2d2"
    )
    static let light = ThemeSwatches(
        bg: "#e9f1ff", side: "#f4f8ff", card: "#ffffff",
        accent: "#007aff", text: "#0a1424", muted: "#586a86"
    )
}

// MARK: - Plugin catalog (plugins/catalog.json)

/// One plugin in Raven's bundled plugin catalog.
struct PluginSummary: Codable, Identifiable, Hashable {
    let id: String
    let description: String?
    let version: String?
    let author: String?
    let permissions: [String]?
    let platforms: [String]?
    let enabledByDefault: Bool?
    let readme: String?

    /// "call-timer" -> "Call Timer".
    var displayName: String {
        id.split(separator: "-")
            .map { $0.prefix(1).uppercased() + $0.dropFirst() }
            .joined(separator: " ")
    }

    var detail: String {
        guard let description, !description.isEmpty else { return "A Raven plugin." }
        return description
    }

    var platformList: [String] {
        guard let platforms, !platforms.isEmpty else { return ["desktop"] }
        return platforms
    }
}

struct PluginCatalog: Codable {
    let schemaVersion: Int
    let plugins: [PluginSummary]
}

// MARK: - Latest release (api.github.com/repos/ravenwo/raven/releases/latest)

/// What a release asset is for, read from its file name.
enum AssetKind: String, CaseIterable, Hashable {
    case windowsInstaller
    case macDiskImage
    case browserExtensionChrome
    case browserExtensionFirefox
    case macInstaller
    case macLoader
    case theme
    case other

    init(name: String) {
        let lower = name.lowercased()
        if lower == "raveninstaller.exe" {
            self = .windowsInstaller
        } else if lower == "raven.dmg" {
            self = .macDiskImage
        } else if lower == "raven-web-chrome.zip" {
            self = .browserExtensionChrome
        } else if lower == "raven-web-firefox.zip" {
            self = .browserExtensionFirefox
        } else if lower == "raven-macos.sh" {
            self = .macInstaller
        } else if lower == "liquid-glass.theme.css" {
            self = .theme
        } else if lower.hasPrefix("libraven_loader-macos-") && lower.hasSuffix(".dylib") {
            self = .macLoader
        } else {
            self = .other
        }
    }

    var title: String {
        switch self {
        case .windowsInstaller: return "Windows installer"
        case .macDiskImage: return "Raven for macOS"
        case .browserExtensionChrome: return "Raven Web for Chrome"
        case .browserExtensionFirefox: return "Raven Web for Firefox"
        case .macInstaller: return "macOS installer script"
        case .macLoader: return "macOS loader"
        case .theme: return "Liquid Glass theme"
        case .other: return "Release file"
        }
    }

    var subtitle: String {
        switch self {
        case .windowsInstaller: return "RavenInstaller.exe · Windows 10 or 11 (x64)"
        case .macDiskImage: return "Raven.dmg · Apple silicon and Intel Macs"
        case .browserExtensionChrome: return "raven-web-chrome.zip · Chrome, Edge, Brave"
        case .browserExtensionFirefox: return "raven-web-firefox.zip · Firefox 128 or newer"
        case .macInstaller: return "raven-macos.sh · installs and updates Raven.app"
        case .macLoader: return "Raven's macOS loader library"
        case .theme: return "liquid-glass.theme.css · added by the Raven installers"
        case .other: return "Asset on the GitHub release"
        }
    }

    var systemImage: String {
        switch self {
        case .windowsInstaller: return "desktopcomputer"
        case .macDiskImage: return "laptopcomputer"
        case .browserExtensionChrome, .browserExtensionFirefox: return "safari.fill"
        case .macInstaller, .macLoader: return "shippingbox.fill"
        case .theme: return "paintpalette.fill"
        case .other: return "doc.fill"
        }
    }

    /// The kind to show first in the download list, or nil for "other".
    static let featured: [AssetKind] = [
        .windowsInstaller, .macDiskImage, .browserExtensionChrome, .browserExtensionFirefox, .theme,
    ]
}

struct ReleaseInfo: Codable, Hashable {
    struct Asset: Codable, Identifiable, Hashable {
        let name: String
        let size: Int
        let browserDownloadURL: URL
        let contentType: String?

        var id: String { name }
        var kind: AssetKind { AssetKind(name: name) }

        enum CodingKeys: String, CodingKey {
            case name, size
            case browserDownloadURL = "browser_download_url"
            case contentType = "content_type"
        }

        /// "1.2 MB" and the like.
        var sizeText: String {
            ByteCountFormatter.string(fromByteCount: Int64(size), countStyle: .file)
        }
    }

    let tagName: String
    let name: String?
    let publishedAt: String?
    let htmlURL: URL
    let assets: [Asset]

    enum CodingKeys: String, CodingKey {
        case tagName = "tag_name"
        case name
        case publishedAt = "published_at"
        case htmlURL = "html_url"
        case assets
    }

    /// "v0.3.7" -> "0.3.7".
    var version: String {
        tagName.hasPrefix("v") ? String(tagName.dropFirst()) : tagName
    }

    var publishedDate: Date? {
        guard let publishedAt else { return nil }
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let date = formatter.date(from: publishedAt) { return date }
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.date(from: publishedAt)
    }

    /// Assets of `kind`, in release order.
    func assets(of kind: AssetKind) -> [Asset] {
        assets.filter { $0.kind == kind }
    }

    /// Assets that are not one of the featured downloads.
    var otherAssets: [Asset] {
        assets.filter { !AssetKind.featured.contains($0.kind) && $0.kind != .other }
    }
}
