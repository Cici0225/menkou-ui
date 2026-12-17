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
            .padding(.horizontal, 20)
            .padding(.bottom, 18)
        }
        .preferredColorScheme(.light)
    }
}

private struct MenkouAmbientBackground: View {
    var body: some View {
        ZStack {
            MenkouDesign.background

            Circle()
                .fill(Color(hex: 0x60A5FA).opacity(0.24))
                .frame(width: 340, height: 340)
                .blur(radius: 70)
                .offset(x: -120, y: -120)

            Circle()
                .fill(Color(hex: 0xA78BFA).opacity(0.18))
                .frame(width: 300, height: 300)
                .blur(radius: 72)
                .offset(x: 150, y: 120)

            Circle()
                .fill(Color(hex: 0x67E8F9).opacity(0.20))
                .frame(width: 320, height: 320)
                .blur(radius: 78)
                .offset(x: -80, y: 420)
        }
        .ignoresSafeArea()
    }
}
