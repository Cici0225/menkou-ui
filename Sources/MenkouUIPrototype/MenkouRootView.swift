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
        ZStack {
            MenkouDesign.background

            Circle()
                .fill(Color(hex: 0x3B82F6).opacity(0.30))
                .frame(width: 380, height: 380)
                .blur(radius: 72)
                .offset(x: -130, y: -110)

            Circle()
                .fill(Color(hex: 0x8B5CF6).opacity(0.24))
                .frame(width: 330, height: 330)
                .blur(radius: 76)
                .offset(x: 160, y: 140)

            Circle()
                .fill(Color(hex: 0x22D3EE).opacity(0.26))
                .frame(width: 360, height: 360)
                .blur(radius: 80)
                .offset(x: -90, y: 430)

            Circle()
                .fill(Color(hex: 0xF472B6).opacity(0.18))
                .frame(width: 320, height: 320)
                .blur(radius: 82)
                .offset(x: 170, y: 560)
        }
        .ignoresSafeArea()
    }
}