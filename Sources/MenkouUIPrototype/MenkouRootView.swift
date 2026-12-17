import SwiftUI

struct MenkouRootView: View {
    @State private var selection: AppTab = .home
    @StateObject private var homeCoordinator = HomeScrollCoordinator()

    var body: some View {
        ZStack(alignment: .bottom) {
            MenkouAmbientBackground()

            NavigationStack {
                Group {
                    switch selection {
                    case .home:
                        HomeView(coordinator: homeCoordinator)
                    case .messages:
                        MessagesView()
                    case .settings:
                        SettingsView()
                    }
                }
                .toolbarBackground(.hidden, for: .navigationBar)
                .background(Color.clear)
            }

            FloatingTabBar(
                selection: $selection,
                isExpanded: $homeCoordinator.isExpanded
            )
            .padding(.horizontal, 32)
            .padding(.bottom, 18)
        }
        .preferredColorScheme(.light)
    }
}

private struct MenkouAmbientBackground: View {
    var body: some View {
        Color(hex: 0xF2F2F7)
            .ignoresSafeArea()
    }
}