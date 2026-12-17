import SwiftUI

struct HomeView: View {
    @ObservedObject private var model = MenkouAppModel.shared

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                DoorMonitorCard(
                    events: model.events,
                    monitorTitle: model.monitorTitle,
                    monitorImageURL: model.monitorImageURL,
                    onLiveVideo: { model.performLiveVideo() },
                    onGuestPassword: { model.performGuestPassword() },
                    onOpenEvents: { model.performOpenEvents() }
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