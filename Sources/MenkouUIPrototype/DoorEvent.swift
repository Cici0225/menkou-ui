import SwiftUI

struct DoorEvent: Identifiable {
    let id = UUID()
    let timeText: String
    let gradient: [Color]
}

extension DoorEvent {
    static let sample: [DoorEvent] = [
        DoorEvent(
            timeText: "23 分钟前",
            gradient: [Color(hex: 0x64748B), Color(hex: 0x1E293B)]
        ),
        DoorEvent(
            timeText: "24 分钟前",
            gradient: [Color(hex: 0x111827), Color(hex: 0x475569)]
        ),
        DoorEvent(
            timeText: "26 分钟前",
            gradient: [Color(hex: 0x94A3B8), Color(hex: 0x334155)]
        )
    ]
}
