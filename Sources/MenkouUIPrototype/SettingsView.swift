import SwiftUI

struct SettingsView: View {
    private let accountRows = [
        SettingRow(title: "个人信息", icon: "person.crop.circle.fill"),
        SettingRow(title: "账号安全", icon: "shield.fill"),
        SettingRow(title: "关怀模式", icon: "textformat.size")
    ]

    private let generalRows = [
        SettingRow(title: "通用", icon: "gearshape.fill"),
        SettingRow(title: "隐私", icon: "hand.raised.fill"),
        SettingRow(title: "关于", icon: "info.circle.fill")
    ]

    var body: some View {
        ScrollView {
            MenkouGlassGroup(spacing: 16) {
                VStack(spacing: 16) {
                    profileCard
                    section(rows: accountRows)
                    section(rows: generalRows)

                    Button {
                        // 接入现有退出登录流程
                    } label: {
                        Text("退出登录")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(Color(hex: 0xDC2626))
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .menkouSystemGlass(cornerRadius: 22, interactive: true)
                    .padding(.horizontal, MenkouDesign.pageHorizontalPadding)
                }
                .padding(.top, 16)
                .padding(.bottom, 120)
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color.clear)
        .navigationTitle("设置")
        .navigationBarTitleDisplayMode(.large)
    }

    private var profileCard: some View {
        HStack(spacing: 14) {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color(hex: 0xF9A8D4), Color(hex: 0xEC4899)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 58, height: 58)
                .overlay(Image(systemName: "person.fill").foregroundStyle(.white))

            VStack(alignment: .leading, spacing: 4) {
                Text("我的账号")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(MenkouDesign.textPrimary)
                Text("账号信息与安全设置")
                    .font(.system(size: 13))
                    .foregroundStyle(MenkouDesign.textSecondary)
            }

            Spacer()
            Image(systemName: "chevron.right")
                .foregroundStyle(MenkouDesign.textSecondary)
        }
        .padding(16)
        .menkouSystemGlass(cornerRadius: 24)
        .padding(.horizontal, MenkouDesign.pageHorizontalPadding)
    }

    private func section(rows: [SettingRow]) -> some View {
        VStack(spacing: 0) {
            ForEach(rows) { row in
                Button {
                    // 接入现有 ModuleMySetting 路由
                } label: {
                    HStack(spacing: 14) {
                        Image(systemName: row.icon)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(row.tint)
                            .frame(width: 34, height: 34)

                        Text(row.title)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(
                                row.isDestructive
                                    ? Color(hex: 0xDC2626)
                                    : MenkouDesign.textPrimary
                            )

                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(MenkouDesign.textSecondary)
                    }
                    .padding(.horizontal, 16)
                    .frame(height: 58)
                }
                .buttonStyle(MenkouSettingRowPressStyle())

                if row.id != rows.last?.id {
                    Divider()
                        .padding(.leading, 64)
                        .overlay(Color(hex: 0x94A3B8).opacity(0.18))
                }
            }
        }
        .menkouSystemGlass(cornerRadius: 24)
        .padding(.horizontal, MenkouDesign.pageHorizontalPadding)
    }
}

private struct MenkouSettingRowPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.72 : 1)
            .scaleEffect(configuration.isPressed ? 0.99 : 1)
            .animation(MenkouDesign.pressAnimation, value: configuration.isPressed)
    }
}
