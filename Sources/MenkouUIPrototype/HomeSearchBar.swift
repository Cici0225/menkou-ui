import SwiftUI

struct HomeSearchBar: View {
    let isCollapsed: Bool
    @Binding var query: String
    let moreAction: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(MenkouDesign.textSecondary)

            TextField(
                isCollapsed ? "搜索" : "搜索设备、事件、短视频",
                text: $query
            )
            .font(.system(size: 15))
            .foregroundStyle(MenkouDesign.textPrimary)
            .lineLimit(1)
            .minimumScaleFactor(0.82)
            .autocorrectionDisabled()
            .textFieldStyle(.plain)
            .accessibilityLabel("搜索设备、事件、短视频")
            .accessibilityIdentifier("home.searchField")

            Spacer(minLength: 0)

            Button(action: moreAction) {
                Image(systemName: "ellipsis")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(MenkouDesign.textPrimary)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(MenkouGlassButtonStyle(cornerRadius: 18))
            .accessibilityLabel("全局更多")
            .accessibilityIdentifier("home.globalMore")
        }
        .padding(.horizontal, 12)
        .frame(
            height: isCollapsed
                ? MenkouDesign.searchHeightCollapsed
                : MenkouDesign.searchHeightExpanded
        )
        .menkouGlass(cornerRadius: 22)
        .animation(MenkouDesign.spring, value: isCollapsed)
    }
}
