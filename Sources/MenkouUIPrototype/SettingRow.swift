import SwiftUI

struct SettingRow: Identifiable {
    let id = UUID()
    let title: String
    let icon: String
    let tint: Color
    let isDestructive: Bool

    init(
        title: String,
        icon: String,
        tint: Color = MenkouDesign.primary,
        isDestructive: Bool = false
    ) {
        self.title = title
        self.icon = icon
        self.tint = tint
        self.isDestructive = isDestructive
    }
}
