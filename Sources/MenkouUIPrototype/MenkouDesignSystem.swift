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
    static let tabHeightExpanded: CGFloat = 64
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

extension View {
    /// iOS 26+ uses the system Liquid Glass material; older systems fall back to ultra-thin material.
    @ViewBuilder
    func menkouGlass(
        cornerRadius: CGFloat = 24,
        interactive: Bool = false,
        dark: Bool = false
    ) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        let borderColor = dark
            ? Color.white.opacity(0.18)
            : Color.white.opacity(0.72)
        let shadowColor = Color(hex: 0x0F172A).opacity(dark ? 0.20 : 0.14)

        if #available(iOS 26.0, *) {
            self
                .glassEffect(
                    menkouGlassStyle(interactive: interactive, dark: dark),
                    in: shape
                )
                .overlay(shape.stroke(borderColor, lineWidth: 1))
                .shadow(color: shadowColor, radius: 18, x: 0, y: 10)
        } else {
            self
                .background {
                    if dark {
                        shape.fill(Color.black.opacity(0.42))
                    } else {
                        shape.fill(.ultraThinMaterial)
                    }
                }
                .overlay(shape.stroke(borderColor, lineWidth: 1))
                .shadow(color: shadowColor, radius: 18, x: 0, y: 10)
        }
    }

    /// 结果构建器里不能写变量赋值，把 Glass 的配置提取成独立函数。
    @available(iOS 26.0, *)
    private func menkouGlassStyle(interactive: Bool, dark: Bool) -> Glass {
        var style = interactive ? Glass.regular.interactive() : Glass.regular
        if dark {
            style = style.tint(Color.black.opacity(0.38))
        }
        return style
    }
}

struct MenkouGlassButtonStyle: ButtonStyle {
    var cornerRadius: CGFloat = MenkouDesign.controlRadius

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.965 : 1)
            .animation(MenkouDesign.pressAnimation, value: configuration.isPressed)
            .menkouGlass(cornerRadius: cornerRadius, interactive: true)
    }
}
