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
    static let searchHeightExpanded: CGFloat = 54
    static let searchHeightCollapsed: CGFloat = 44
    static let tabHeightExpanded: CGFloat = 60
    static let tabBarMaxWidth: CGFloat = 348
    static let tabBarCornerRadius: CGFloat = 30
    static let lensDiameter: CGFloat = 56
    static let collapsedHomeDiameter: CGFloat = 64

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

// MARK: - Liquid glass layers

/// Translucent, airy glass fill: ultra-thin material blur + low-opacity tint + specular sheen.
struct MenkouGlassSurface<S: InsettableShape>: View {
    let shape: S
    var dark: Bool = false

    var body: some View {
        ZStack {
            // 1. Real backdrop blur. Slightly translucent so the refraction stays clear instead of milky.
            shape.fill(.ultraThinMaterial)
                .opacity(dark ? 0.92 : 0.90)

            // 2. Tint wash: keeps the glass light and airy.
            shape.fill(
                LinearGradient(
                    stops: [
                        .init(color: Color.white.opacity(dark ? 0.10 : 0.26), location: 0.0),
                        .init(color: Color.white.opacity(dark ? 0.02 : 0.05), location: 0.45),
                        .init(color: Color.white.opacity(dark ? 0.05 : 0.12), location: 1.0)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )

            // 3. Specular sheen: bright top-left streak, clear middle, soft bounce at bottom-right.
            shape.fill(
                LinearGradient(
                    stops: [
                        .init(color: Color.white.opacity(dark ? 0.34 : 0.78), location: 0.0),
                        .init(color: Color.white.opacity(dark ? 0.10 : 0.22), location: 0.09),
                        .init(color: Color.clear, location: 0.32),
                        .init(color: Color.clear, location: 0.60),
                        .init(color: Color.white.opacity(dark ? 0.06 : 0.13), location: 0.86),
                        .init(color: Color.white.opacity(dark ? 0.20 : 0.36), location: 1.0)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )

            // 4. Cool bottom reflection, like light refracting through the lower rim.
            shape.fill(
                LinearGradient(
                    colors: [
                        Color.clear,
                        Color(hex: 0x7DD3FC).opacity(dark ? 0.07 : 0.16)
                    ],
                    startPoint: .center,
                    endPoint: .bottom
                )
            )

            // 5. Inner top highlight: the glass "thickness" line.
            shape.inset(by: 1.1)
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(dark ? 0.48 : 0.90),
                            Color.white.opacity(0.0)
                        ],
                        startPoint: .top,
                        endPoint: .center
                    ),
                    lineWidth: 1.0
                )
                .blur(radius: 0.35)
        }
    }
}

/// Glass rim: bright top-left bevel, cool/dark bottom-right bevel, optional prismatic dispersion.
struct MenkouGlassRim<S: InsettableShape>: View {
    let shape: S
    var dark: Bool = false
    var chromatic: Bool = false

    var body: some View {
        ZStack {
            if chromatic {
                shape.strokeBorder(
                    AngularGradient(
                        stops: [
                            .init(color: Color.white.opacity(0.95), location: 0.0),
                            .init(color: Color(hex: 0x7DD3FC).opacity(0.85), location: 0.14),
                            .init(color: Color.white.opacity(0.30), location: 0.28),
                            .init(color: Color(hex: 0xC4B5FD).opacity(0.80), location: 0.44),
                            .init(color: Color.white.opacity(0.28), location: 0.58),
                            .init(color: Color(hex: 0xF9A8D4).opacity(0.75), location: 0.74),
                            .init(color: Color.white.opacity(0.90), location: 0.90),
                            .init(color: Color.white.opacity(0.95), location: 1.0)
                        ],
                        center: .center
                    ),
                    lineWidth: 1.6
                )
                .blur(radius: 0.25)
            }

            shape.strokeBorder(
                LinearGradient(
                    stops: [
                        .init(color: Color.white.opacity(dark ? 0.75 : 0.98), location: 0.0),
                        .init(color: Color.white.opacity(dark ? 0.24 : 0.46), location: 0.20),
                        .init(color: Color.white.opacity(dark ? 0.10 : 0.18), location: 0.52),
                        .init(color: Color(hex: 0x94A3B8).opacity(dark ? 0.28 : 0.30), location: 0.82),
                        .init(color: Color.white.opacity(dark ? 0.42 : 0.82), location: 1.0)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: 1.25
            )

            shape.strokeBorder(
                Color(hex: 0x0F172A).opacity(dark ? 0.0 : 0.07),
                lineWidth: 0.45
            )
        }
    }
}

/// Circular glass bubble used for the long-press / drag selection lens on the tab bar.
struct MenkouLensView: View {
    let diameter: CGFloat

    var body: some View {
        ZStack {
            Circle()
                .fill(.ultraThinMaterial)
                .opacity(0.92)

            Circle()
                .fill(
                    LinearGradient(
                        stops: [
                            .init(color: Color.white.opacity(0.62), location: 0.0),
                            .init(color: Color.white.opacity(0.10), location: 0.40),
                            .init(color: Color.clear, location: 0.62),
                            .init(color: Color.white.opacity(0.20), location: 1.0)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            // Bright specular hotspot near the top-left.
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.white.opacity(0.75), Color.white.opacity(0.0)],
                        center: UnitPoint(x: 0.30, y: 0.20),
                        startRadius: 0,
                        endRadius: diameter * 0.62
                    )
                )

            Circle()
                .inset(by: 1.4)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.92), Color.white.opacity(0.0)],
                        startPoint: .top,
                        endPoint: .center
                    ),
                    lineWidth: 1.1
                )
                .blur(radius: 0.3)

            Circle()
                .strokeBorder(
                    AngularGradient(
                        stops: [
                            .init(color: Color.white.opacity(0.98), location: 0.0),
                            .init(color: Color(hex: 0x67E8F9).opacity(0.95), location: 0.16),
                            .init(color: Color.white.opacity(0.30), location: 0.30),
                            .init(color: Color(hex: 0xC4B5FD).opacity(0.90), location: 0.46),
                            .init(color: Color.white.opacity(0.30), location: 0.60),
                            .init(color: Color(hex: 0xF9A8D4).opacity(0.88), location: 0.76),
                            .init(color: Color.white.opacity(0.95), location: 0.92),
                            .init(color: Color.white.opacity(0.98), location: 1.0)
                        ],
                        center: .center
                    ),
                    lineWidth: 1.8
                )
                .blur(radius: 0.2)

            Circle()
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.98),
                            Color.white.opacity(0.25),
                            Color(hex: 0x94A3B8).opacity(0.45),
                            Color.white.opacity(0.85)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.1
                )
        }
        .frame(width: diameter, height: diameter)
        .shadow(color: Color(hex: 0x1E3A8A).opacity(0.24), radius: 14, x: 0, y: 8)
        .shadow(color: Color.white.opacity(0.55), radius: 3, x: 0, y: 0)
    }
}

extension View {
    /// Custom liquid glass treatment used consistently on every control.
    @ViewBuilder
    func menkouGlass(
        cornerRadius: CGFloat = 24,
        interactive: Bool = false,
        dark: Bool = false,
        chromatic: Bool = false
    ) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        self
            .background {
                MenkouGlassSurface(shape: shape, dark: dark)
            }
            .clipShape(shape)
            .overlay {
                MenkouGlassRim(shape: shape, dark: dark, chromatic: chromatic)
            }
            .shadow(
                color: Color(hex: dark ? 0x000000 : 0x1E3A8A).opacity(dark ? 0.30 : 0.18),
                radius: 20,
                x: 0,
                y: 10
            )
    }
}

struct MenkouGlassButtonStyle: ButtonStyle {
    var cornerRadius: CGFloat = MenkouDesign.controlRadius
    var dark: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.965 : 1)
            .animation(MenkouDesign.pressAnimation, value: configuration.isPressed)
            .menkouGlass(cornerRadius: cornerRadius, interactive: true, dark: dark)
    }
}