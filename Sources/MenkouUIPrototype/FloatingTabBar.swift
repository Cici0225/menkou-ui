import SwiftUI

struct FloatingTabBar: View {
    @Binding var selection: AppTab
    @Binding var isExpanded: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            HStack(spacing: 4) {
                ForEach(AppTab.allCases) { tab in
                    Button {
                        selection = tab
                        isExpanded = true
                    } label: {
                        VStack(spacing: 3) {
                            ZStack(alignment: .topTrailing) {
                                Image(systemName: tab.systemImage)
                                    .font(.system(size: 20, weight: .semibold))
                                    .frame(width: 24, height: 24)

                                if tab.hasUnreadBadge {
                                    Circle()
                                        .fill(Color(hex: 0xEF4444))
                                        .frame(width: 8, height: 8)
                                        .overlay(Circle().stroke(Color.white, lineWidth: 2))
                                        .offset(x: 7, y: -5)
                                }
                            }

                            Text(tab.title)
                                .font(.caption2.weight(.semibold))
                                .lineLimit(1)
                                .minimumScaleFactor(0.82)
                        }
                        .frame(width: 64, height: 52)
                        .foregroundStyle(
                            selection == tab ? MenkouDesign.primary : MenkouDesign.textSecondary
                        )
                        .background {
                            if selection == tab {
                                RoundedRectangle(cornerRadius: 22, style: .continuous)
                                    .fill(
                                        LinearGradient(
                                            colors: [
                                                Color.white.opacity(0.72),
                                                Color.white.opacity(0.30)
                                            ],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                                            .stroke(Color.white.opacity(0.58), lineWidth: 1)
                                    )
                                    .shadow(color: Color(hex: 0x0F172A).opacity(0.08), radius: 8, x: 0, y: 4)
                            }
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(MenkouTabPressStyle())
                    .accessibilityLabel(tab.title)
                    .accessibilityIdentifier("tab.\(tab.rawValue)")
                    .accessibilityAddTraits(selection == tab ? .isSelected : [])
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 10)
            .frame(height: MenkouDesign.tabHeightExpanded)
            .menkouGlass(cornerRadius: 30)
            .opacity(isExpanded ? 1 : 0)
            .scaleEffect(isExpanded ? 1 : 0.86, anchor: .bottomLeading)
            .allowsHitTesting(isExpanded)

            Button {
                selection = .home
                isExpanded = true
            } label: {
                Image(systemName: AppTab.home.systemImage)
                    .font(.system(size: 24, weight: .semibold))
                    .frame(
                        width: MenkouDesign.collapsedHomeDiameter,
                        height: MenkouDesign.collapsedHomeDiameter
                    )
                    .foregroundStyle(MenkouDesign.primary)
            }
            .buttonStyle(
                MenkouGlassButtonStyle(
                    cornerRadius: MenkouDesign.collapsedHomeDiameter / 2
                )
            )
            .opacity(isExpanded ? 0 : 1)
            .scaleEffect(isExpanded ? 0.65 : 1, anchor: .bottomLeading)
            .allowsHitTesting(!isExpanded)
            .accessibilityLabel("回到主页并展开导航")
            .accessibilityIdentifier("collapsed.homeFAB")
        }
        .frame(maxWidth: .infinity)
        .gesture(
            DragGesture(minimumDistance: 10)
                .onEnded { value in
                    if value.translation.height > 18 {
                        isExpanded = false
                    } else if value.translation.height < -18 {
                        isExpanded = true
                    }
                }
        )
        .animation(
            reduceMotion ? nil : MenkouDesign.spring,
            value: isExpanded
        )
    }
}

private struct MenkouTabPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .animation(MenkouDesign.pressAnimation, value: configuration.isPressed)
    }
}
