import SwiftUI

struct EventThumbnail: View {
    let event: DoorEvent

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: event.gradient,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Image(systemName: "video")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(Color.white.opacity(0.38))
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            Text(event.timeText)
                .font(.system(size: 10.5, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .menkouGlass(cornerRadius: 999, dark: true)
                .padding(5)
        }
        .frame(width: 84, height: 70)
        .shadow(color: Color(hex: 0x0F172A).opacity(0.16), radius: 10, x: 0, y: 6)
        .accessibilityLabel("事件缩略图，\(event.timeText)")
    }
}
