import SwiftUI

struct DoorMonitorCard: View {
    let events: [DoorEvent]
    let monitorTitle: String
    let monitorImageURL: URL?
    var onLiveVideo: () -> Void
    var onGuestPassword: () -> Void
    var onOpenEvents: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            monitor

            MenkouGlassGroup(spacing: 12) {
                HStack(spacing: 12) {
                    actionButton(
                        title: "实时视频",
                        systemImage: "play.fill",
                        action: onLiveVideo,
                        identifier: "home.liveVideo"
                    )

                    actionButton(
                        title: "访客密码",
                        systemImage: "key.fill",
                        action: onGuestPassword,
                        identifier: "home.guestPassword"
                    )
                }
            }

            MenkouGlassGroup(spacing: 12) {
                HStack(alignment: .center, spacing: 8) {
                    if events.isEmpty {
                        Text("暂无最近事件")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(MenkouDesign.textSecondary)
                            .frame(maxWidth: .infinity, minHeight: 70, alignment: .leading)
                            .padding(.leading, 8)
                    } else {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(events) { event in
                                    EventThumbnail(event: event)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }

                    Button(action: onOpenEvents) {
                        Text("更多")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(MenkouDesign.textSecondary)
                            .frame(minHeight: 44)
                            .padding(.horizontal, 6)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("查看当前门锁的全部事件和录像")
                    .accessibilityIdentifier("home.eventsMore")
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 10)
                .menkouSystemGlass(cornerRadius: 24)
            }
            .padding(.bottom, 4)
        }
    }

    private var monitor: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(hex: 0x94A3B8).opacity(0.42),
                            Color(hex: 0x64748B).opacity(0.28)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            if let url = monitorImageURL {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    default:
                        Color.clear
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                Image(systemName: "photo")
                    .font(.system(size: 34, weight: .regular))
                    .foregroundStyle(Color.white.opacity(0.78))
            }

            VStack {
                HStack {
                    Text(monitorTitle)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.22), radius: 8, x: 0, y: 2)
                        .lineLimit(1)

                    Spacer()

                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: 0xF9A8D4), Color(hex: 0xEC4899)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 38, height: 38)
                        .overlay(
                            Image(systemName: "person.fill")
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(.white)
                        )
                }
                .padding(16)

                Spacer()
            }
        }
        .frame(height: 480)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .accessibilityLabel("门锁实时监控窗口")
    }

    private func actionButton(
        title: String,
        systemImage: String,
        action: @escaping () -> Void,
        identifier: String
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: systemImage)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(MenkouDesign.primary)
                    .frame(width: 34, height: 34)
                    .background(Color.white.opacity(0.62), in: Circle())
                    .overlay(
                        Circle().stroke(Color.white.opacity(0.75), lineWidth: 0.8)
                    )

                Text(title)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(MenkouDesign.textPrimary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 58)
            .contentShape(RoundedRectangle(cornerRadius: MenkouDesign.controlRadius, style: .continuous))
        }
        .buttonStyle(.plain)
        .menkouSystemGlass(cornerRadius: MenkouDesign.controlRadius, interactive: true)
        .accessibilityIdentifier(identifier)
    }
}