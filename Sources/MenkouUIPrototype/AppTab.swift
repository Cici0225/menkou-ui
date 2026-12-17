import SwiftUI

enum AppTab: String, CaseIterable, Identifiable {
    case home
    case messages
    case settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: return "主页"
        case .messages: return "消息"
        case .settings: return "设置"
        }
    }

    var systemImage: String {
        switch self {
        case .home: return "house.fill"
        case .messages: return "bubble.left.fill"
        case .settings: return "gearshape.fill"
        }
    }

    var hasUnreadBadge: Bool {
        self == .messages
    }
}
