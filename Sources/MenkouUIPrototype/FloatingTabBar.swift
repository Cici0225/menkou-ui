import SwiftUI
import UIKit

struct FloatingTabBar: View {
    @Binding var selection: AppTab
    @Binding var isExpanded: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var barWidth: CGFloat = 0
    @State private var lensActive = false
    @State private var lensX: CGFloat = 0
    @State private var hoveredIndex: Int? = nil
    @State private var pressTask: Task<Void, Never>? = nil

    private let tabs = AppTab.allCases

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            expandedBar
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
        .frame(maxWidth: MenkouDesign.tabBarMaxWidth)
        .animation(
            reduceMotion ? nil : MenkouDesign.spring,
            value: isExpanded
        )
        .onChange(of: isExpanded) { expanded in
            if !expanded { resetLens() }
        }
        .onDisappear {
            pressTask?.cancel()
            pressTask = nil
        }
    }

    // MARK: - Expanded capsule bar

    private var expandedBar: some View {
        ZStack(alignment: .leading) {
            HStack(spacing: 0) {
                ForEach(Array(tabs.indices), id: \.self) { index in
                    tabItem(tabs[index], index: index)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: MenkouDesign.tabHeightExpanded)
            .background(
                GeometryReader { proxy in
                    Color.clear
                        .onAppear { barWidth = proxy.size.width }
                        .onChange(of: proxy.size.width) { newWidth in
                            barWidth = newWidth
                        }
                }
            )
            .menkouGlass(cornerRadius: MenkouDesign.tabBarCornerRadius)

            if lensActive, let index = hoveredIndex, index < tabs.count {
                lensBubble(for: tabs[index])
                    .position(x: lensX, y: MenkouDesign.tabHeightExpanded / 2)
                    .allowsHitTesting(false)
                    .transition(
                        .asymmetric(
                            insertion: .scale(scale: 0.68).combined(with: .opacity),
                            removal: .scale(scale: 0.86).combined(with: .opacity)
                        )
                    )
            }
        }
        .frame(height: MenkouDesign.tabHeightExpanded)
        .contentShape(
            RoundedRectangle(
                cornerRadius: MenkouDesign.tabBarCornerRadius,
                style: .continuous
            )
        )
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    if !lensActive {
                        scheduleLens(fromX: value.startLocation.x)
                    }
                    if lensActive {
                        moveLens(to: value.location.x)
                    }
                }
                .onEnded { value in
                    finishDrag(value)
                }
        )
    }

    private func tabItem(_ tab: AppTab, index: Int) -> some View {
        let isSelected = selection == tab

        return VStack(spacing: 2) {
            ZStack(alignment: .topTrailing) {
                Image(systemName: tab.systemImage)
                    .font(.system(size: 21, weight: .semibold))
                    .frame(width: 26, height: 26)

                if tab.hasUnreadBadge {
                    Circle()
                        .fill(Color(hex: 0xEF4444))
                        .frame(width: 8, height: 8)
                        .overlay(Circle().stroke(Color.white, lineWidth: 2))
                        .offset(x: 6, y: -4)
                }
            }

            Text(tab.title)
                .font(.system(size: 11, weight: .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.85)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 50)
        .foregroundStyle(
            isSelected
                ? MenkouDesign.primary
                : MenkouDesign.textSecondary.opacity(0.92)
        )
        .background {
            if isSelected && !lensActive {
                TabSelectionBubble()
                    .frame(width: 78, height: 46)
                    .transition(.opacity.combined(with: .scale(scale: 0.88)))
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(tab.title)
        .accessibilityAddTraits(.isButton)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityAction {
            selection = tab
            isExpanded = true
        }
        .accessibilityIdentifier("tab.\(tab.rawValue)")
    }

    private func lensBubble(for tab: AppTab) -> some View {
        ZStack {
            MenkouLensView(diameter: MenkouDesign.lensDiameter)

            VStack(spacing: 1) {
                Image(systemName: tab.systemImage)
                    .font(.system(size: 20, weight: .semibold))
                Text(tab.title)
                    .font(.system(size: 9, weight: .semibold))
                    .lineLimit(1)
            }
            .foregroundStyle(MenkouDesign.primary)
        }
    }

    // MARK: - Gesture state

    private func scheduleLens(fromX startX: CGFloat) {
        guard pressTask == nil, !lensActive else { return }

        pressTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 320_000_000)
            guard !Task.isCancelled, !lensActive else { return }

            let clamped = clampedLensX(startX)
            withAnimation(
                reduceMotion
                    ? nil
                    : Animation.spring(response: 0.26, dampingFraction: 0.74)
            ) {
                lensActive = true
                lensX = clamped
                hoveredIndex = index(forX: startX)
            }
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        }
    }

    private func moveLens(to fingerX: CGFloat) {
        let newIndex = index(forX: fingerX)
        let newX = clampedLensX(fingerX)

        if hoveredIndex != newIndex {
            UISelectionFeedbackGenerator().selectionChanged()
        }

        withAnimation(
            reduceMotion
                ? nil
                : Animation.interactiveSpring(response: 0.22, dampingFraction: 0.84)
        ) {
            lensX = newX
            hoveredIndex = newIndex
        }
    }

    private func finishDrag(_ value: DragGesture.Value) {
        pressTask?.cancel()
        pressTask = nil

        if lensActive {
            if let index = hoveredIndex, index < tabs.count {
                selection = tabs[index]
                isExpanded = true
            }
            withAnimation(
                reduceMotion
                    ? nil
                    : Animation.spring(response: 0.28, dampingFraction: 0.80)
            ) {
                lensActive = false
                hoveredIndex = nil
            }
            return
        }

        let translation = value.translation
        if translation.height > 18 {
            withAnimation(reduceMotion ? nil : MenkouDesign.spring) {
                isExpanded = false
            }
        } else if translation.height < -18 {
            withAnimation(reduceMotion ? nil : MenkouDesign.spring) {
                isExpanded = true
            }
        } else if abs(translation.width) < 16, abs(translation.height) < 16 {
            // Short tap on a tab.
            let index = index(forX: value.startLocation.x)
            selection = tabs[index]
            isExpanded = true
        }
    }

    private func resetLens() {
        pressTask?.cancel()
        pressTask = nil
        lensActive = false
        hoveredIndex = nil
    }

    private func index(forX x: CGFloat) -> Int {
        guard barWidth > 0 else { return 0 }
        let ratio = min(max(x / barWidth, 0), 0.9999)
        return min(Int(ratio * CGFloat(tabs.count)), tabs.count - 1)
    }

    private func clampedLensX(_ x: CGFloat) -> CGFloat {
        let margin = MenkouDesign.lensDiameter / 2 + 2
        guard barWidth > margin * 2 else { return barWidth / 2 }
        return min(max(x, margin), barWidth - margin)
    }
}

private struct TabSelectionBubble: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 21, style: .continuous)
            .fill(
                LinearGradient(
                    stops: [
                        .init(color: Color.white.opacity(0.66), location: 0.0),
                        .init(color: Color.white.opacity(0.26), location: 0.55),
                        .init(color: Color.white.opacity(0.38), location: 1.0)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 21, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.98),
                                Color.white.opacity(0.32),
                                Color(hex: 0x93C5FD).opacity(0.60)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.1
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 21, style: .continuous)
                    .inset(by: 1.1)
                    .stroke(
                        LinearGradient(
                            colors: [Color.white.opacity(0.55), Color.white.opacity(0.0)],
                            startPoint: .top,
                            endPoint: .center
                        ),
                        lineWidth: 0.8
                    )
            )
            .shadow(color: Color(hex: 0x1E3A8A).opacity(0.12), radius: 8, x: 0, y: 4)
            .shadow(color: Color.white.opacity(0.50), radius: 2, x: 0, y: 0)
    }
}