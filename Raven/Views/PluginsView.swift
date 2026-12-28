import SwiftUI

/// The bundled plugin catalog with a search field.
struct PluginsView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.colorScheme) private var scheme
    @State private var query = ""

    var body: some View {
        let palette = GlassPalette(scheme: scheme)
        NavigationStack {
            ZStack {
                LiquidBackground()
                ScrollView {
                    LazyVStack(spacing: 10) {
                        content(palette)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 28)
                }
                .scrollIndicators(.hidden)
                .refreshable { await model.forceReloadPlugins() }
            }
            .navigationTitle("Plugins")
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search plugins")
        }
    }

    @ViewBuilder
    private func content(_ palette: GlassPalette) -> some View {
        switch model.plugins {
        case .idle, .loading:
            LoadingRow(text: "Loading the plugin catalog…")
        case .failed(let message):
            FailureCard(title: "The plugin catalog could not load.", message: message) {
                Task { await model.forceReloadPlugins() }
            }
        case .loaded(let plugins):
            let needle = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            let matches = needle.isEmpty ? plugins : plugins.filter { plugin in
                plugin.displayName.lowercased().contains(needle)
                    || plugin.id.lowercased().contains(needle)
                    || (plugin.description ?? "").lowercased().contains(needle)
            }
            if matches.isEmpty {
                GlassCard(cornerRadius: 22) {
                    Text(needle.isEmpty ? "The Plugin Catalog is empty right now." : "No plugins match “\(query)”.")
                        .font(.footnote)
                        .foregroundStyle(palette.muted)
                }
            } else {
                HStack {
                    Text(needle.isEmpty ? "\(plugins.count) bundled plugins" : "\(matches.count) of \(plugins.count) plugins")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(palette.muted)
                    Spacer()
                }
                .padding(.horizontal, 6)
                .padding(.bottom, 2)
                ForEach(matches) { plugin in
                    PluginRow(plugin: plugin)
                }
            }
        }
    }
}
