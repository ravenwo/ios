import SwiftUI

/// A card in Apple's Liquid Glass style. On iOS 26 and later, built with
/// Xcode 26 (Swift 6.2 or newer), the system's own `glassEffect` draws it;
/// earlier iOS versions and earlier Xcode versions get a frosted material
/// with a bright hairline edge, a top sheen and a soft shadow.
private struct GlassCardModifier: ViewModifier {
    var cornerRadius: CGFloat
    var tint: Color?

    @Environment(\.colorScheme) private var scheme

    func body(content: Content) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            content.glassEffect(glass, in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        } else {
            frosted(content)
        }
        #else
        frosted(content)
        #endif
    }

    private func frosted(_ content: Content) -> some View {
        let palette = GlassPalette(scheme: scheme)
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        return content
            .background(.ultraThinMaterial, in: shape)
            .overlay(
                shape
                    .fill(
                        LinearGradient(
                            colors: [palette.sheen, .clear],
                            startPoint: .topLeading,
                            endPoint: .center
                        )
                    )
                    .allowsHitTesting(false)
            )
            .overlay(
                shape.strokeBorder(
                    LinearGradient(
                        colors: [palette.edgeStrong, palette.edgeSoft, palette.edgeSoft],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
                .allowsHitTesting(false)
            )
            .shadow(color: palette.shadow, radius: 22, x: 0, y: 10)
    }

    #if compiler(>=6.2)
    @available(iOS 26.0, *)
    private var glass: Glass {
        if let tint {
            return Glass.regular.tint(tint).interactive()
        }
        return Glass.regular.interactive()
    }
    #endif
}

extension View {
    /// Puts this view on a Liquid Glass card.
    func glassCard(cornerRadius: CGFloat = 28, tint: Color? = nil) -> some View {
        modifier(GlassCardModifier(cornerRadius: cornerRadius, tint: tint))
    }
}

/// Padded, full-width glass card for a screen section.
struct GlassCard<Content: View>: View {
    var cornerRadius: CGFloat = 28
    var padding: CGFloat = 16
    let content: Content

    init(cornerRadius: CGFloat = 28, padding: CGFloat = 16, @ViewBuilder content: () -> Content) {
        self.cornerRadius = cornerRadius
        self.padding = padding
        self.content = content()
    }

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassCard(cornerRadius: cornerRadius)
    }
}

/// A capsule button that fits the glass cards.
struct GlassButtonStyle: ButtonStyle {
    var prominent: Bool = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.footnote.weight(.semibold))
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .foregroundStyle(prominent ? Color.white : Color.primary)
            .background(
                prominent ? Color.accentColor.opacity(configuration.isPressed ? 0.75 : 1) : Color.primary.opacity(0.08),
                in: Capsule()
            )
            .overlay(Capsule().strokeBorder(Color.white.opacity(prominent ? 0.3 : 0.22), lineWidth: 0.75))
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}
