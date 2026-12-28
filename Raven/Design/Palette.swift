import Foundation
import SwiftUI

extension Color {
    /// Reads `#rrggbb`, `#rrggbbaa`, `#rgb` or `#rgba`; a bad value gives gray.
    init(hex: String) {
        var value = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if value.hasPrefix("#") { value.removeFirst() }
        var rgb: UInt64 = 0
        let scanned = Scanner(string: value).scanHexInt64(&rgb)
        switch (scanned, value.count) {
        case (true, 6):
            self.init(
                .sRGB,
                red: Double((rgb >> 16) & 0xff) / 255,
                green: Double((rgb >> 8) & 0xff) / 255,
                blue: Double(rgb & 0xff) / 255,
                opacity: 1
            )
        case (true, 8):
            self.init(
                .sRGB,
                red: Double((rgb >> 24) & 0xff) / 255,
                green: Double((rgb >> 16) & 0xff) / 255,
                blue: Double((rgb >> 8) & 0xff) / 255,
                opacity: Double(rgb & 0xff) / 255
            )
        default:
            self.init(.sRGB, red: 0.5, green: 0.5, blue: 0.55, opacity: 1)
        }
    }
}

/// The Liquid Glass colors of the app's own interface. They follow the
/// system's light or dark appearance, like Apple's Liquid Glass does.
struct GlassPalette {
    let scheme: ColorScheme

    var isDark: Bool { scheme == .dark }

    var backgroundTop: Color { Color(hex: isDark ? "#081222" : "#dfeaff") }
    var backgroundBottom: Color { Color(hex: isDark ? "#0b1730" : "#eef5ff") }
    var glowBlue: Color { Color(hex: isDark ? "#0a84ff" : "#4aa8ff") }
    var glowViolet: Color { Color(hex: isDark ? "#7c4dff" : "#a78bfa") }
    var glowTeal: Color { Color(hex: isDark ? "#2dd4bf" : "#5eead4") }
    var glowOpacity: Double { isDark ? 0.42 : 0.34 }

    var ink: Color { Color(hex: isDark ? "#f2f7ff" : "#0a1424") }
    var muted: Color { Color(hex: isDark ? "#9db2d2" : "#586a86") }
    var accent: Color { Color(hex: isDark ? "#0a84ff" : "#007aff") }
    var accentSoft: Color { Color(hex: isDark ? "#64b5ff" : "#0060df") }

    var edgeStrong: Color { Color.white.opacity(isDark ? 0.42 : 0.95) }
    var edgeSoft: Color { Color.white.opacity(isDark ? 0.14 : 0.4) }
    var sheen: Color { Color.white.opacity(isDark ? 0.12 : 0.3) }
    var shadow: Color { Color.black.opacity(isDark ? 0.35 : 0.14) }
    var chipFill: Color { isDark ? Color.white.opacity(0.12) : Color.black.opacity(0.06) }
    var danger: Color { Color(hex: isDark ? "#ff8a9b" : "#b3261e") }
}

/// The soft multi-color backdrop the glass cards float over.
struct LiquidBackground: View {
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let palette = GlassPalette(scheme: scheme)
        ZStack {
            LinearGradient(
                colors: [palette.backgroundTop, palette.backgroundBottom],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            GeometryReader { proxy in
                let size = proxy.size
                Circle()
                    .fill(RadialGradient(
                        colors: [palette.glowBlue.opacity(palette.glowOpacity), .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: size.width * 0.55
                    ))
                    .frame(width: size.width * 1.15, height: size.width * 1.15)
                    .position(x: size.width * 0.08, y: size.height * 0.06)
                Circle()
                    .fill(RadialGradient(
                        colors: [palette.glowViolet.opacity(palette.glowOpacity * 0.9), .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: size.width * 0.5
                    ))
                    .frame(width: size.width, height: size.width)
                    .position(x: size.width * 0.98, y: size.height * 0.22)
                Circle()
                    .fill(RadialGradient(
                        colors: [palette.glowTeal.opacity(palette.glowOpacity * 0.8), .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: size.width * 0.55
                    ))
                    .frame(width: size.width * 1.2, height: size.width * 1.2)
                    .position(x: size.width * 0.5, y: size.height * 1.04)
            }
        }
        .ignoresSafeArea()
    }
}
