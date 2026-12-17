import SwiftUI

enum AppTab: String, CaseIterable, Identifiable {
    case home
    case messages
    case settings
    case search

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: return "主页"
        case .messages: return "消息"
        case .settings: return "设置"
        case .search: return "搜索"
        }
    }

    var systemImage: String {
        switch self {
        case .home: return "house.fill"
        case .messages: return "bubble.left.fill"
        case .settings: return "gearshape.fill"
        case .search: return "magnifyingglass"
        }
    }

    var hasUnreadBadge: Bool {
        self == .messages
    }
}
