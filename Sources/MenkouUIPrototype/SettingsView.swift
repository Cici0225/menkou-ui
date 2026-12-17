import SwiftUI

struct SettingsView: View {
    @ObservedObject private var model = MenkouAppModel.shared
    @State private var showLogoutConfirm = false

    private let accountRows = [
        SettingRow(title: "个人信息", icon: "person.crop.circle.fill", entry: "PersonalInfo"),
        SettingRow(title: "账号安全", icon: "shield.fill", entry: "AccountSafeNative"),
        SettingRow(title: "关怀模式", icon: "textformat.size", entry: "setting")
    ]

    private let generalRows = [
        SettingRow(title: "通用", icon: "gearshape.fill", entry: "CommonSetting"),
        SettingRow(title: "隐私", icon: "hand.raised.fill", entry: "PrivacySetting"),
        SettingRow(title: "关于", icon: "info.circle.fill", entry: "AboutNative")
    ]

    var body: some View {
        ScrollView {
            MenkouGlassGroup(spacing: 16) {
                VStack(spacing: 16) {
                    Button {
                        model.performOpenProfile()
                    } label: {
                        profileCard
                    }
                    .buttonStyle(.plain)

                    section(rows: accountRows)
                    section(rows: generalRows)

                    Button {
                        showLogoutConfirm = true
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
        .alert("退出登录", isPresented: $showLogoutConfirm) {
            Button("取消", role: .cancel) {}
            Button("退出登录", role: .destructive) {
                model.performLogout()
            }
        } message: {
            Text("退出后需要重新登录萤石账号。")
        }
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
                .overlay(
                    Group {
                        if model.accountInitial.isEmpty {
                            Image(systemName: "person.fill")
                                .foregroundStyle(.white)
                        } else {
                            Text(model.accountInitial)
                                .font(.system(size: 23, weight: .bold))
                                .foregroundStyle(.white)
                        }
                    }
                )

            VStack(alignment: .leading, spacing: 4) {
                Text(model.accountName)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(MenkouDesign.textPrimary)
                    .lineLimit(1)
                Text(model.accountSubtitle)
                    .font(.system(size: 13))
                    .foregroundStyle(MenkouDesign.textSecondary)
                    .lineLimit(1)
            }

            Spacer()
            Image(systemName: "chevron.right")
                .foregroundStyle(MenkouDesign.textSecondary)
        }
        .padding(16)
        .menkouSystemGlass(cornerRadius: 24)
        .padding(.horizontal, MenkouDesign.pageHorizontalPadding)
        .contentShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private func section(rows: [SettingRow]) -> some View {
        VStack(spacing: 0) {
            ForEach(rows) { row in
                Button {
                    model.performOpenSetting(row.entry)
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