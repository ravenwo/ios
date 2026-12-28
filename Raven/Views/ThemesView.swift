import SwiftUI
import UIKit

/// The theme gallery: Liquid Glass first, then the Theme Catalog.
struct ThemesView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let palette = GlassPalette(scheme: scheme)
        NavigationStack {
            ZStack {
                LiquidBackground()
                ScrollView {
                    LazyVStack(spacing: 12) {
                        NavigationLink {
                            LiquidGlassDetailView()
                        } label: {
                            ThemeCard(
                                name: LiquidGlass.name,
                                detail: LiquidGlass.summary,
                                author: LiquidGlass.author,
                                mode: "Adaptive",
                                swatches: scheme == .dark ? LiquidGlass.dark : LiquidGlass.light
                            )
                        }
                        .buttonStyle(.plain)
                        catalog(palette)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 28)
                }
                .scrollIndicators(.hidden)
                .refreshable { await model.forceReloadThemes() }
            }
            .navigationTitle("Themes")
            .navigationDestination(for: ThemeSummary.self) { theme in
                ThemeDetailView(theme: theme)
            }
        }
    }

    @ViewBuilder
    private func catalog(_ palette: GlassPalette) -> some View {
        switch model.themes {
        case .idle, .loading:
            LoadingRow(text: "Loading the theme catalog…")
        case .failed(let message):
            FailureCard(title: "The theme catalog could not load.", message: message) {
                Task { await model.forceReloadThemes() }
            }
        case .loaded(let themes):
            // Liquid Glass is shown first as the built-in card, so skip its catalog copy.
            let catalogThemes = themes.filter { $0.id != LiquidGlass.id }
            if catalogThemes.isEmpty {
                GlassCard(cornerRadius: 22) {
                    Text("The Theme Catalog is empty right now.")
                        .font(.footnote)
                        .foregroundStyle(palette.muted)
                }
            } else {
                ForEach(catalogThemes) { theme in
                    NavigationLink(value: theme) {
                        ThemeCard(
                            name: theme.name,
                            detail: theme.detail,
                            author: theme.displayAuthor,
                            mode: theme.mode?.capitalized,
                            swatches: theme.swatches
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

/// A catalog theme with a mock chat preview, its colors and its link.
struct ThemeDetailView: View {
    let theme: ThemeSummary
    @Environment(\.colorScheme) private var scheme
    @State private var copied = false

    private var themeURL: URL? { URL(string: theme.url) }

    var body: some View {
        let palette = GlassPalette(scheme: scheme)
        ZStack {
            LiquidBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    GlassCard {
                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader(title: "Preview", systemImage: "eye.fill")
                            ThemePreview(swatches: theme.swatches)
                            SwatchRow(swatches: theme.swatches)
                        }
                    }
                    GlassCard {
                        VStack(alignment: .leading, spacing: 10) {
                            SectionHeader(title: "About this theme", systemImage: "info.circle")
                            Text(theme.detail)
                                .font(.footnote)
                                .foregroundStyle(palette.muted)
                            HStack(spacing: 6) {
                                Pill(text: theme.displayAuthor, systemImage: "person.fill")
                                if let version = theme.version, !version.isEmpty {
                                    Pill(text: "v\(version)", systemImage: "tag.fill")
                                }
                                if let mode = theme.mode, !mode.isEmpty {
                                    Pill(text: mode.capitalized, systemImage: "circle.lefthalf.filled")
                                }
                            }
                        }
                    }
                    GlassCard {
                        VStack(alignment: .leading, spacing: 10) {
                            SectionHeader(title: "Use it", systemImage: "sparkles")
                            Text("In Discord, open User Settings → Raven Settings → Themes, import this theme by its URL, and turn it on.")
                                .font(.footnote)
                                .foregroundStyle(palette.muted)
                            HStack(spacing: 10) {
                                Button {
                                    UIPasteboard.general.string = theme.url
                                    copied = true
                                } label: {
                                    Label(copied ? "Copied" : "Copy theme URL", systemImage: copied ? "checkmark" : "doc.on.doc")
                                }
                                .buttonStyle(GlassButtonStyle())
                                if let themeURL {
                                    Link(destination: themeURL) {
                                        Label("Download", systemImage: "arrow.down.circle")
                                    }
                                    .buttonStyle(GlassButtonStyle(prominent: false))
                                }
                            }
                        }
                    }
                }
                .padding(16)
            }
            .scrollIndicators(.hidden)
        }
        .navigationTitle(theme.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// The Liquid Glass theme with previews in dark and light mode.
struct LiquidGlassDetailView: View {
    @Environment(\.colorScheme) private var scheme
    @State private var previewIsLight = false
    @State private var copied = false

    var body: some View {
        let palette = GlassPalette(scheme: scheme)
        let swatches = previewIsLight ? LiquidGlass.light : LiquidGlass.dark
        ZStack {
            LiquidBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    GlassCard {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                SectionHeader(title: "Preview", systemImage: "eye.fill")
                                Spacer()
                                Picker("Preview mode", selection: $previewIsLight) {
                                    Text("Dark").tag(false)
                                    Text("Light").tag(true)
                                }
                                .pickerStyle(.segmented)
                                .frame(width: 138)
                            }
                            ThemePreview(swatches: swatches)
                            SwatchRow(swatches: swatches)
                            Text(LiquidGlass.summary)
                                .font(.footnote)
                                .foregroundStyle(palette.muted)
                        }
                    }
                    GlassCard {
                        VStack(alignment: .leading, spacing: 10) {
                            SectionHeader(title: "About this theme", systemImage: "info.circle")
                            Text("Liquid Glass keeps the backdrop opaque and lays translucent glass surfaces over it: deep blue-black in dark mode and a cool sky-tinted white in light mode. Bright hairline edges, a 1.5× corner radius scale and rounded chat rows carry the look of Apple's Liquid Glass. The theme has no fixed mode, so it follows Discord's dark and light appearance.")
                                .font(.footnote)
                                .foregroundStyle(palette.muted)
                                .fixedSize(horizontal: false, vertical: true)
                            HStack(spacing: 6) {
                                Pill(text: "Raven", systemImage: "person.fill")
                                Pill(text: "v\(LiquidGlass.version)", systemImage: "tag.fill")
                                Pill(text: "Adaptive", systemImage: "circle.lefthalf.filled")
                            }
                        }
                    }
                    GlassCard {
                        VStack(alignment: .leading, spacing: 10) {
                            SectionHeader(title: "Use it", systemImage: "sparkles")
                            Text("The Windows and macOS installers put liquid-glass.theme.css in Raven's themes folder for you. In Discord, open User Settings → Raven Settings → Themes → Liquid Glass and turn it on. The theme is also listed in the Theme Catalog.")
                                .font(.footnote)
                                .foregroundStyle(palette.muted)
                                .fixedSize(horizontal: false, vertical: true)
                            HStack(spacing: 10) {
                                Button {
                                    UIPasteboard.general.string = LiquidGlass.themeURL.absoluteString
                                    copied = true
                                } label: {
                                    Label(copied ? "Copied" : "Copy theme URL", systemImage: copied ? "checkmark" : "doc.on.doc")
                                }
                                .buttonStyle(GlassButtonStyle())
                                Link(destination: LiquidGlass.sourceURL) {
                                    Label("View file", systemImage: "chevron.left.forwardslash.chevron.right")
                                }
                                .buttonStyle(GlassButtonStyle(prominent: false))
                            }
                        }
                    }
                }
                .padding(16)
            }
            .scrollIndicators(.hidden)
        }
        .navigationTitle("Liquid Glass")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { previewIsLight = scheme == .light }
    }
}
