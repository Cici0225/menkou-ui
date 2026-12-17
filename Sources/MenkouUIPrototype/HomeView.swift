import SwiftUI

struct HomeView: View {
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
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
        .scrollContentBackground(.hidden)
        .background(Color.clear)
        .navigationTitle("")
        .toolbar(.hidden, for: .navigationBar)
    }
}
