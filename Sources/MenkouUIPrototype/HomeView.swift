import SwiftUI

struct HomeScrollOffsetKey: PreferenceKey {
    static var defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

struct HomeView: View {
    @ObservedObject var coordinator: HomeScrollCoordinator
    @State private var query = ""

    var body: some View {
        VStack(spacing: 0) {
            HomeSearchBar(
                isCollapsed: !coordinator.isExpanded,
                query: $query,
                moreAction: {}
            )
            .padding(.horizontal, MenkouDesign.pageHorizontalPadding)
            .padding(.top, 8)

            ScrollView {
                VStack(spacing: 16) {
                    GeometryReader { proxy in
                        Color.clear.preference(
                            key: HomeScrollOffsetKey.self,
                            value: proxy.frame(in: .named("homeScroll")).minY
                        )
                    }
                    .frame(height: 0)

                    DoorMonitorCard(
                        events: DoorEvent.sample,
                        onLiveVideo: {},
                        onGuestPassword: {},
                        onOpenEvents: {}
                    )
                }
                .padding(.horizontal, MenkouDesign.pageHorizontalPadding)
                .padding(.top, 16)
                .padding(.bottom, 120)
            }
            .coordinateSpace(name: "homeScroll")
            .scrollContentBackground(.hidden)
            .onPreferenceChange(HomeScrollOffsetKey.self) { offset in
                coordinator.updateScrollOffset(offset)
            }
        }
        .background(Color.clear)
        .navigationTitle("")
    }
}
