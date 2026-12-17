import SwiftUI

struct MessageItem: Identifiable {
    let id = UUID()
    let title: String
    let preview: String
    let time: String
    let icon: String
    var isUnread: Bool = false
}

struct MessagesView: View {
    private let items = [
        MessageItem(
            title: "门锁提醒",
            preview: "有人在门前停留，可查看实时视频或事件录像。",
            time: "23 分钟前",
            icon: "bell.fill",
            isUnread: true
        ),
        MessageItem(
            title: "访客密码",
            preview: "临时密码已生成，有效期为 2 小时。",
            time: "1 小时前",
            icon: "key.fill",
            isUnread: true
        ),
        MessageItem(
            title: "设备状态",
            preview: "门锁电量正常，Wi-Fi 连接稳定。",
            time: "昨天",
            icon: "wifi"
        )
    ]

    var body: some View {
        ScrollView {
            MenkouGlassGroup(spacing: 12) {
                VStack(spacing: 12) {
                    ForEach(items) { item in
                        HStack(spacing: 14) {
                            ZStack(alignment: .topTrailing) {
                                Image(systemName: item.icon)
                                    .font(.system(size: 18, weight: .semibold))
                                    .foregroundStyle(MenkouDesign.primary)
                                    .frame(width: 44, height: 44)
                                    .background(
                                        MenkouDesign.primary.opacity(0.12),
                                        in: Circle()
                                    )

                                if item.isUnread {
                                    Circle()
                                        .fill(Color(hex: 0xEF4444))
                                        .frame(width: 9, height: 9)
                                        .overlay(Circle().stroke(Color.white, lineWidth: 2))
                                        .offset(x: 3, y: -3)
                                }
                            }
                            .frame(width: 44, height: 44)

                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(item.title)
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundStyle(MenkouDesign.textPrimary)
                                    Spacer()
                                    Text(item.time)
                                        .font(.caption)
                                        .foregroundStyle(MenkouDesign.textSecondary)
                                }

                                Text(item.preview)
                                    .font(.system(size: 14))
                                    .foregroundStyle(MenkouDesign.textSecondary)
                                    .lineLimit(2)
                            }
                        }
                        .padding(14)
                        .menkouSystemGlass(cornerRadius: 22)
                    }
                }
                .padding(.horizontal, MenkouDesign.pageHorizontalPadding)
                .padding(.top, 16)
                .padding(.bottom, 120)
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color.clear)
        .navigationTitle("消息")
        .navigationBarTitleDisplayMode(.large)
    }
}
