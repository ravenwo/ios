import Foundation

/// Where the companion app reads its data: the same public files Raven's
/// desktop runtime uses.
enum RavenAPI {
    static let themeCatalogURL = URL(string: "https://raw.githubusercontent.com/ravenwo/themes/main/index.json")!
    static let pluginCatalogURL = URL(string: "https://raw.githubusercontent.com/ravenwo/raven/main/plugins/catalog.json")!
    static let latestReleaseURL = URL(string: "https://api.github.com/repos/ravenwo/raven/releases/latest")!
    static let releasesPageURL = URL(string: "https://github.com/ravenwo/raven/releases/latest")!
    static let repositoryURL = URL(string: "https://github.com/ravenwo/raven")!
    static let themesRepositoryURL = URL(string: "https://github.com/ravenwo/themes")!
    static let pluginsRepositoryURL = URL(string: "https://github.com/ravenwo/plugins")!
    static let communityURL = URL(string: "https://discord.gg/m6NyWQkaSc")!

    static func fetch<T: Decodable>(_ type: T.Type, from url: URL) async throws -> T {
        var request = URLRequest(url: url)
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("Raven-iOS/\(AppInfo.version)", forHTTPHeaderField: "User-Agent")
        request.timeoutInterval = 20
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
        return try JSONDecoder().decode(T.self, from: data)
    }

    static func themes() async throws -> [ThemeSummary] {
        try await fetch(ThemeIndex.self, from: themeCatalogURL).themes
    }

    static func plugins() async throws -> [PluginSummary] {
        try await fetch(PluginCatalog.self, from: pluginCatalogURL).plugins
            .sorted { $0.displayName.localizedCaseInsensitiveCompare($1.displayName) == .orderedAscending }
    }

    static func latestRelease() async throws -> ReleaseInfo {
        try await fetch(ReleaseInfo.self, from: latestReleaseURL)
    }
}

enum AppInfo {
    static let version: String =
        (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String) ?? "0.3.7"
}
