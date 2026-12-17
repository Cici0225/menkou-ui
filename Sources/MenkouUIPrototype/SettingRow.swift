import SwiftUI

struct SettingRow: Identifiable {
    let id = UUID()
    let title: String
    let icon: String
    let tint: Color
    let isDestructive: Bool
    /// Backend route key consumed by MenkouRuntime in the VideoGo hybrid build.
    let entry: String

    init(
        title: String,
        icon: String,
        tint: Color = MenkouDesign.primary,
        isDestructive: Bool = false,
        entry: String = "setting"
    ) {
        self.title = title
        self.icon = icon
        self.tint = tint
        self.isDestructive = isDestructive
        self.entry = entry
    }
}