import SwiftUI

@MainActor
final class HomeScrollCoordinator: ObservableObject {
    @Published var isExpanded = true
    private var lastOffset: CGFloat = 0

    func updateScrollOffset(_ offset: CGFloat) {
        let delta = offset - lastOffset
        if delta < -8 {
            isExpanded = false
        } else if delta > 8 {
            isExpanded = true
        }
        lastOffset = offset
    }
}
