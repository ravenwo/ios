import SwiftUI

/// Downloads for the latest release and the steps to install them.
struct HomeView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let palette = GlassPalette(scheme: scheme)
        NavigationStack {
            ZStack {
                LiquidBackground()
                ScrollView {
                    VStack(spacing: 16) {
                        header(palette)
                        downloadCard(palette)
                        installCard(palette)
                        liquidGlassCard(palette)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 28)
                }
                .scrollIndicators(.hidden)
                .refreshable { await model.refreshAll() }
            }
            .navigationTitle("Get Raven")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func header(_ palette: GlassPalette) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 14) {
                    RavenMark(size: 56)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Raven")
                            .font(.title2.weight(.bold))
                            .foregroundStyle(palette.ink)
                        Text("Plugins, themes and more for Discord Phoenix.")
                            .font(.footnote)
                            .foregroundStyle(palette.muted)
                    }
                }
                HStack(spacing: 6) {
                    Pill(text: "Windows", systemImage: "desktopcomputer")
                    Pill(text: "macOS", systemImage: "laptopcomputer")
                    Pill(text: "Browser", systemImage: "safari.fill")
                }
                if case .loaded(let release) = model.release {
                    Text("Latest release: v\(release.version)")
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(palette.ink.opacity(0.85))
                }
            }
        }
    }

    private func downloadCard(_ palette: GlassPalette) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(title: "Download", systemImage: "arrow.down.circle.fill")
                switch model.release {
                case .idle, .loading:
                    HStack(spacing: 10) {
                        ProgressView()
                        Text("Checking the latest release…")
                            .font(.footnote)
                            .foregroundStyle(palette.muted)
                    }
                    .padding(.vertical, 6)
                case .failed(let message):
                    VStack(alignment: .leading, spacing: 10) {
                        Text("The release list could not load. \(message)")
                            .font(.footnote)
                            .foregroundStyle(palette.muted)
                        HStack(spacing: 10) {
                            Button {
                                Task { await model.forceReloadRelease() }
                            } label: {
                                Label("Try again", systemImage: "arrow.clockwise")
                            }
                            .buttonStyle(GlassButtonStyle(prominent: false))
                            Link(destination: RavenAPI.releasesPageURL) {
                                Label("GitHub Releases", systemImage: "arrow.up.right.square")
                            }
                            .buttonStyle(GlassButtonStyle())
                        }
                    }
                case .loaded(let release):
                    VStack(spacing: 8) {
                        ForEach(AssetKind.featured, id: \.self) { kind in
                            ForEach(release.assets(of: kind)) { asset in
                                DownloadRow(asset: asset)
                            }
                        }
                    }
                    if !release.otherAssets.isEmpty {
                        DisclosureGroup("More release files") {
                            VStack(spacing: 8) {
                                ForEach(release.otherAssets) { asset in
                                    DownloadRow(asset: asset)
                                }
                            }
                            .padding(.top, 8)
                        }
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(palette.ink.opacity(0.85))
                        .tint(palette.muted)
                    }
                }
            }
        }
    }

    private func installCard(_ palette: GlassPalette) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(title: "Install", systemImage: "list.number")
                step(1, "Windows: run RavenInstaller.exe and click Install. It needs no administrator rights.", palette)
                step(2, "macOS: open Raven.dmg and double-click Install Raven.command, then open Raven.app.", palette)
                step(3, "Browser: unpack raven-web-chrome.zip or raven-web-firefox.zip and load the folder as an unpacked extension.", palette)
                step(4, "In Discord, open User Settings → Raven Settings → Themes → Liquid Glass and turn it on. The Raven installers add the theme to your themes folder for you.", palette)
            }
        }
    }

    private func step(_ number: Int, _ text: String, _ palette: GlassPalette) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text("\(number)")
                .font(.caption.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: 22, height: 22)
                .background(palette.accent, in: Circle())
            Text(text)
                .font(.footnote)
                .foregroundStyle(palette.ink.opacity(0.88))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func liquidGlassCard(_ palette: GlassPalette) -> some View {
        NavigationLink {
            LiquidGlassDetailView()
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(title: "Liquid Glass", systemImage: "sparkles")
                Text(LiquidGlass.summary)
                    .font(.footnote)
                    .foregroundStyle(palette.muted)
                ThemePreview(swatches: palette.isDark ? LiquidGlass.dark : LiquidGlass.light)
                HStack {
                    Text("Open theme preview")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(palette.accentSoft)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(palette.muted)
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassCard()
        }
        .buttonStyle(.plain)
    }
}
