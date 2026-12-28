import SwiftUI

/// The Raven mark: a Liquid Glass tile with a white feather.
struct RavenMark: View {
    var size: CGFloat = 64

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: size * 0.235, style: .continuous)
        ZStack {
            shape.fill(
                LinearGradient(
                    colors: [Color(hex: "#0a84ff"), Color(hex: "#5ac8fa")],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            shape.fill(
                RadialGradient(
                    colors: [Color.white.opacity(0.5), .clear],
                    center: UnitPoint(x: 0.28, y: 0.18),
                    startRadius: 0,
                    endRadius: size * 0.6
                )
            )
            Group {
                Capsule()
                    .fill(.white)
                    .frame(width: size * 0.11, height: size * 0.46)
                    .rotationEffect(.degrees(24))
                    .offset(x: -size * 0.16, y: 0)
                Capsule()
                    .fill(.white.opacity(0.82))
                    .frame(width: size * 0.11, height: size * 0.42)
                    .rotationEffect(.degrees(24))
                    .offset(x: 0, y: size * 0.02)
                Capsule()
                    .fill(.white.opacity(0.64))
                    .frame(width: size * 0.11, height: size * 0.36)
                    .rotationEffect(.degrees(24))
                    .offset(x: size * 0.15, y: size * 0.05)
            }
            shape.strokeBorder(
                LinearGradient(
                    colors: [.white.opacity(0.55), .white.opacity(0.08)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: max(1, size * 0.02)
            )
        }
        .frame(width: size, height: size)
    }
}

/// Small uppercase heading for a card section.
struct SectionHeader: View {
    let title: String
    let systemImage: String
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let palette = GlassPalette(scheme: scheme)
        HStack(spacing: 7) {
            Image(systemName: systemImage)
                .font(.footnote.weight(.bold))
                .foregroundStyle(palette.accentSoft)
            Text(title.uppercased())
                .font(.caption.weight(.bold))
                .tracking(0.8)
                .foregroundStyle(palette.muted)
        }
    }
}

/// A small glass capsule with a label.
struct Pill: View {
    let text: String
    var systemImage: String?
    @Environment(\.colorScheme) private var scheme

    init(text: String, systemImage: String? = nil) {
        self.text = text
        self.systemImage = systemImage
    }

    var body: some View {
        let palette = GlassPalette(scheme: scheme)
        HStack(spacing: 4) {
            if let systemImage {
                Image(systemName: systemImage).font(.caption2.weight(.semibold))
            }
            Text(text).font(.caption.weight(.semibold))
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 4)
        .foregroundStyle(palette.ink.opacity(0.9))
        .background(palette.chipFill, in: Capsule())
        .overlay(Capsule().strokeBorder(palette.edgeSoft, lineWidth: 0.5))
    }
}

/// A theme's six colors, in a compact grid.
struct SwatchGrid: View {
    let swatches: ThemeSwatches
    var cell: CGFloat = 13

    var body: some View {
        let colors = [swatches.bg, swatches.side, swatches.card, swatches.accent, swatches.text, swatches.muted]
        let columns = Array(repeating: GridItem(.fixed(cell), spacing: 3), count: 3)
        LazyVGrid(columns: columns, spacing: 3) {
            ForEach(Array(colors.enumerated()), id: \.offset) { _, hex in
                RoundedRectangle(cornerRadius: cell * 0.32, style: .continuous)
                    .fill(Color(hex: hex))
                    .frame(width: cell, height: cell)
                    .overlay(
                        RoundedRectangle(cornerRadius: cell * 0.32, style: .continuous)
                            .strokeBorder(.white.opacity(0.25), lineWidth: 0.5)
                    )
            }
        }
        .frame(width: cell * 3 + 6)
    }
}

/// A theme's six colors with their names, side by side.
struct SwatchRow: View {
    let swatches: ThemeSwatches
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let palette = GlassPalette(scheme: scheme)
        let items: [(String, String)] = [
            ("Background", swatches.bg),
            ("Sidebar", swatches.side),
            ("Card", swatches.card),
            ("Accent", swatches.accent),
            ("Text", swatches.text),
            ("Muted", swatches.muted),
        ]
        HStack(spacing: 6) {
            ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                VStack(spacing: 4) {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color(hex: item.1))
                        .frame(height: 28)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .strokeBorder(.white.opacity(0.22), lineWidth: 0.5)
                        )
                    Text(item.0)
                        .font(.system(size: 9, weight: .medium))
                        .foregroundStyle(palette.muted)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
        }
    }
}

/// A small mock Discord window painted with a theme's colors.
struct ThemePreview: View {
    let swatches: ThemeSwatches

    var body: some View {
        let bg = Color(hex: swatches.bg)
        let side = Color(hex: swatches.side)
        let card = Color(hex: swatches.card)
        let accent = Color(hex: swatches.accent)
        let text = Color(hex: swatches.text)
        let muted = Color(hex: swatches.muted)
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    Circle().fill(accent).frame(width: 16, height: 16)
                    RoundedRectangle(cornerRadius: 3).fill(text.opacity(0.85)).frame(width: 26, height: 5)
                }
                ForEach(0..<4, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 3)
                        .fill(index == 1 ? accent.opacity(0.85) : muted.opacity(0.45))
                        .frame(width: index == 1 ? 46 : 38, height: 5)
                }
                Spacer(minLength: 0)
                RoundedRectangle(cornerRadius: 8)
                    .fill(card)
                    .frame(height: 24)
                    .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(.white.opacity(0.14), lineWidth: 0.5))
            }
            .padding(10)
            .frame(width: 76, alignment: .leading)
            .frame(maxHeight: .infinity, alignment: .topLeading)
            .background(side)

            VStack(alignment: .leading, spacing: 9) {
                RoundedRectangle(cornerRadius: 3).fill(text.opacity(0.9)).frame(width: 84, height: 6)
                messageRow(card: card, accent: accent, text: text, muted: muted)
                messageRow(card: card, accent: accent, text: text, muted: muted)
                Spacer(minLength: 0)
                HStack(spacing: 6) {
                    RoundedRectangle(cornerRadius: 9)
                        .fill(card.opacity(0.9))
                        .frame(height: 24)
                        .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(.white.opacity(0.12), lineWidth: 0.5))
                    Circle().fill(accent).frame(width: 22, height: 22)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(bg)
        }
        .frame(height: 196)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(.white.opacity(0.18), lineWidth: 1)
        )
    }

    private func messageRow(card: Color, accent: Color, text: Color, muted: Color) -> some View {
        HStack(alignment: .top, spacing: 7) {
            Circle().fill(accent.opacity(0.9)).frame(width: 18, height: 18)
            VStack(alignment: .leading, spacing: 4) {
                RoundedRectangle(cornerRadius: 2).fill(text.opacity(0.8)).frame(width: 52, height: 4)
                RoundedRectangle(cornerRadius: 2).fill(muted.opacity(0.6)).frame(width: 104, height: 4)
                RoundedRectangle(cornerRadius: 2).fill(muted.opacity(0.4)).frame(width: 72, height: 4)
            }
            .padding(7)
            .background(card.opacity(0.85), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
        }
    }
}

/// A release asset that opens its download when tapped.
struct DownloadRow: View {
    let asset: ReleaseInfo.Asset
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let palette = GlassPalette(scheme: scheme)
        Link(destination: asset.browserDownloadURL) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [palette.accent.opacity(0.95), palette.accent.opacity(0.55)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 40, height: 40)
                    Image(systemName: asset.kind.systemImage)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(asset.kind.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(palette.ink)
                    Text(asset.kind.subtitle)
                        .font(.caption)
                        .foregroundStyle(palette.muted)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 6)
                VStack(alignment: .trailing, spacing: 2) {
                    Text(asset.sizeText)
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(palette.muted)
                    Image(systemName: "arrow.down.circle.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(palette.accentSoft)
                }
            }
            .padding(12)
            .background(palette.chipFill, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(palette.edgeSoft.opacity(0.6), lineWidth: 0.5)
            )
            .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

/// One plugin in the catalog list.
struct PluginRow: View {
    let plugin: PluginSummary
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let palette = GlassPalette(scheme: scheme)
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(plugin.displayName)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(palette.ink)
                Spacer()
                if let version = plugin.version {
                    Text("v\(version)").font(.caption2).foregroundStyle(palette.muted)
                }
            }
            Text(plugin.detail)
                .font(.caption)
                .foregroundStyle(palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 6) {
                ForEach(plugin.platformList, id: \.self) { platform in
                    Pill(
                        text: platform == "mobile" ? "Mobile" : "Desktop",
                        systemImage: platform == "mobile" ? "iphone" : "desktopcomputer"
                    )
                }
                if plugin.enabledByDefault == true {
                    Pill(text: "On by default", systemImage: "checkmark.circle.fill")
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(cornerRadius: 20)
    }
}

/// A row for a screen's loading state.
struct LoadingRow: View {
    let text: String
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let palette = GlassPalette(scheme: scheme)
        HStack(spacing: 10) {
            ProgressView()
            Text(text).font(.footnote).foregroundStyle(palette.muted)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(cornerRadius: 22)
    }
}

/// A card for a screen's error state, with a retry button.
struct FailureCard: View {
    let title: String
    let message: String
    let retry: () -> Void
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let palette = GlassPalette(scheme: scheme)
        GlassCard(cornerRadius: 22) {
            VStack(alignment: .leading, spacing: 8) {
                Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(palette.ink)
                Text(message).font(.footnote).foregroundStyle(palette.muted)
                Button(action: retry) {
                    Label("Try again", systemImage: "arrow.clockwise")
                }
                .buttonStyle(GlassButtonStyle(prominent: false))
            }
        }
    }
}

/// The theme card in the gallery and search results.
struct ThemeCard: View {
    let name: String
    let detail: String
    let author: String
    let mode: String?
    let swatches: ThemeSwatches
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let palette = GlassPalette(scheme: scheme)
        HStack(spacing: 14) {
            SwatchGrid(swatches: swatches, cell: 15)
                .padding(7)
                .background(Color(hex: swatches.bg), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(.white.opacity(0.2), lineWidth: 0.75)
                )
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(name).font(.subheadline.weight(.semibold)).foregroundStyle(palette.ink)
                    if let mode {
                        Text(mode.uppercased())
                            .font(.system(size: 9, weight: .bold))
                            .tracking(0.6)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .foregroundStyle(palette.accentSoft)
                            .background(palette.chipFill, in: Capsule())
                    }
                }
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(palette.muted)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                Text("by \(author)").font(.caption2).foregroundStyle(palette.muted.opacity(0.85))
            }
            Spacer(minLength: 4)
            Image(systemName: "chevron.right")
                .font(.caption.weight(.bold))
                .foregroundStyle(palette.muted)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(cornerRadius: 24)
    }
}
