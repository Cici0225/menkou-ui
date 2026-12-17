import SwiftUI

struct MenkouRootView: View {
    @State private var selection: AppTab = .home
    @StateObject private var searchState = SearchTabState()

    var body: some View {
        TabView(selection: tabSelectionBinding) {
            Tab(AppTab.home.title, systemImage: AppTab.home.systemImage, value: AppTab.home) {
                NavigationStack {
                    HomeView()
                }
            }

            Tab(AppTab.messages.title, systemImage: AppTab.messages.systemImage, value: AppTab.messages) {
                NavigationStack {
                    MessagesView()
                }
            }

            Tab(AppTab.settings.title, systemImage: AppTab.settings.systemImage, value: AppTab.settings) {
                NavigationStack {
                    SettingsView()
                }
            }

            Tab(
                AppTab.search.title,
                systemImage: AppTab.search.systemImage,
                value: AppTab.search,
                role: .search
            ) {
                NavigationStack {
                    SearchTabView(search: searchState)
                }
            }
        }
        .modifier(MenkouTabBarBehaviorModifier())
        .background(Color(hex: 0xF2F2F7).ignoresSafeArea())
        .preferredColorScheme(.light)
    }

    private var tabSelectionBinding: Binding<AppTab> {
        Binding(
            get: { selection },
            set: { newValue in
                if newValue == .search, selection == .search {
                    searchState.isPresented = true
                }
                selection = newValue
            }
        )
    }
}

/// iOS 26+ system Liquid Glass tab bar minimize behavior (mirrors MeloX / Apple docs).
private struct MenkouTabBarBehaviorModifier: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content
                .tabBarMinimizeBehavior(.onScrollDown)
        } else {
            content
        }
    }
}
