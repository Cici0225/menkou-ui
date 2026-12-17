import SwiftUI

enum MenkouDesign {
    static let background = Color(hex: 0xE7F0F9)
    static let card = Color.white.opacity(0.72)
    static let primary = Color(hex: 0x0A7CFF)
    static let textPrimary = Color(hex: 0x102033)
    static let textSecondary = Color(hex: 0x64748B)
    static let controlBackground = Color.white.opacity(0.46)
    static let separator = Color(hex: 0xE2E8F0)

    static let pageHorizontalPadding: CGFloat = 16
    static let cardRadius: CGFloat = 26
    static let controlRadius: CGFloat = 20

    static let spring = Animation.spring(response: 0.34, dampingFraction: 0.82)
    static let pressAnimation = Animation.easeOut(duration: 0.16)
}

extension Color {
    init(hex: UInt, alpha: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: alpha
        )
    }
}

// MARK: - Native Liquid Glass

/// Groups adjacent native Liquid Glass shapes so the system renders and morphs them together.
struct MenkouGlassGroup<Content: View>: View {
    let spacing: CGFloat
    private let content: Content

    init(spacing: CGFloat = 12, @ViewBuilder content: () -> Content) {
        self.spacing = spacing
        self.content = content()
    }

    var body: some View {
        GlassEffectContainer(spacing: spacing) {
            content
        }
    }
}

extension View {
    /// Apple's native Liquid Glass material (iOS 26+).
    func menkouSystemGlass(
        cornerRadius: CGFloat = 24,
        interactive: Bool = false,
        clear: Bool = false
    ) -> some View {
        let baseGlass: Glass = clear ? .clear : .regular
        let effect: Glass = interactive ? baseGlass.interactive() : baseGlass
        return glassEffect(
            effect,
            in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        )
    }

    /// Native Liquid Glass capsule, used for badges sitting on top of imagery.
    func menkouSystemGlassCapsule(clear: Bool = false) -> some View {
        glassEffect(clear ? .clear : .regular, in: Capsule())
    }
}
