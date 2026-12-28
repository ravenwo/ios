import SwiftUI

/// The four tabs of the app. Each screen draws its own Liquid Background
/// behind its scrolling glass cards.
struct RootView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("Get Raven", systemImage: "arrow.down.circle.fill") }
            ThemesView()
                .tabItem { Label("Themes", systemImage: "paintpalette.fill") }
            PluginsView()
                .tabItem { Label("Plugins", systemImage: "puzzlepiece.extension.fill") }
            AboutView()
                .tabItem { Label("About", systemImage: "info.circle.fill") }
        }
        .tint(GlassPalette(scheme: scheme).accent)
        .task { model.loadIfNeeded() }
    }
}
