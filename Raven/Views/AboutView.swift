import SwiftUI

/// Version, links and a note about the Liquid Glass design.
struct AboutView: View {
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let palette = GlassPalette(scheme: scheme)
        NavigationStack {
            ZStack {
                LiquidBackground()
                ScrollView {
                    VStack(spacing: 16) {
                        GlassCard {
                            VStack(spacing: 10) {
                                RavenMark(size: 76)
                                Text("Raven")
                                    .font(.title.weight(.bold))
                                    .foregroundStyle(palette.ink)
                                Text("Version \(AppInfo.version)")
                                    .font(.footnote)
                                    .foregroundStyle(palette.muted)
                                Text("The companion app for Raven, the open-source client modification for Discord Phoenix. Browse themes, plugins and downloads, with a Liquid Glass look that follows this iPhone or iPad.")
                                    .font(.footnote)
                                    .foregroundStyle(palette.muted)
                                    .multilineTextAlignment(.center)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .frame(maxWidth: .infinity)
                        }
                        GlassCard {
                            VStack(alignment: .leading, spacing: 4) {
                                SectionHeader(title: "Links", systemImage: "link")
                                linkRow("Raven on GitHub", url: RavenAPI.repositoryURL, palette: palette)
                                linkRow("Theme catalog", url: RavenAPI.themesRepositoryURL, palette: palette)
                                linkRow("Plugin catalog", url: RavenAPI.pluginsRepositoryURL, palette: palette)
                                linkRow("Join the Discord", url: RavenAPI.communityURL, palette: palette)
                            }
                        }
                        GlassCard {
                            VStack(alignment: .leading, spacing: 6) {
                                SectionHeader(title: "About Liquid Glass", systemImage: "sparkles")
                                Text("The interface uses translucent glass cards over a soft colored backdrop, with bright hairline edges and large rounded corners. On iOS 26 and later the cards use Apple's Liquid Glass effect; earlier versions use frosted materials in the same style.")
                                    .font(.footnote)
                                    .foregroundStyle(palette.muted)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        Text("Raven is not affiliated with Discord Inc. Licensed under EUPL-1.2.")
                            .font(.caption2)
                            .foregroundStyle(palette.muted)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 12)
                    }
                    .padding(16)
                }
                .scrollIndicators(.hidden)
            }
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func linkRow(_ title: String, url: URL, palette: GlassPalette) -> some View {
        Link(destination: url) {
            HStack {
                Text(title)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(palette.ink)
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(palette.muted)
            }
            .padding(.vertical, 9)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
