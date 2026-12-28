import Foundation
import Observation

/// The app's data, loaded once and refreshable by pull to refresh or a button.
@MainActor
@Observable
final class AppModel {
    enum Load<Value> {
        case idle
        case loading
        case loaded(Value)
        case failed(String)
    }

    var themes: Load<[ThemeSummary]> = .idle
    var plugins: Load<[PluginSummary]> = .idle
    var release: Load<ReleaseInfo> = .idle

    func loadIfNeeded() {
        if case .idle = themes { Task { await reloadThemes() } }
        if case .idle = plugins { Task { await reloadPlugins() } }
        if case .idle = release { Task { await reloadRelease() } }
    }

    func refreshAll() async {
        async let themes: Void = reloadThemes()
        async let plugins: Void = reloadPlugins()
        async let release: Void = reloadRelease()
        _ = await (themes, plugins, release)
    }

    func reloadThemes() async {
        if case .loaded = themes { return }
        themes = .loading
        do {
            themes = .loaded(try await RavenAPI.themes())
        } catch {
            themes = .failed(Self.message(for: error))
        }
    }

    func forceReloadThemes() async {
        themes = .loading
        do {
            themes = .loaded(try await RavenAPI.themes())
        } catch {
            themes = .failed(Self.message(for: error))
        }
    }

    func reloadPlugins() async {
        if case .loaded = plugins { return }
        plugins = .loading
        do {
            plugins = .loaded(try await RavenAPI.plugins())
        } catch {
            plugins = .failed(Self.message(for: error))
        }
    }

    func forceReloadPlugins() async {
        plugins = .loading
        do {
            plugins = .loaded(try await RavenAPI.plugins())
        } catch {
            plugins = .failed(Self.message(for: error))
        }
    }

    func reloadRelease() async {
        if case .loaded = release { return }
        release = .loading
        do {
            release = .loaded(try await RavenAPI.latestRelease())
        } catch {
            release = .failed(Self.message(for: error))
        }
    }

    func forceReloadRelease() async {
        release = .loading
        do {
            release = .loaded(try await RavenAPI.latestRelease())
        } catch {
            release = .failed(Self.message(for: error))
        }
    }

    private static func message(for error: Error) -> String {
        if let urlError = error as? URLError {
            switch urlError.code {
            case .notConnectedToInternet, .networkConnectionLost:
                return "You are offline. Check your connection and try again."
            case .timedOut:
                return "The request timed out. Try again in a moment."
            default:
                break
            }
        }
        return error.localizedDescription
    }
}
