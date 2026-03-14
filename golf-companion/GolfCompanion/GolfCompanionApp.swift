import SwiftUI

@main
struct GolfCompanionApp: App {
    @StateObject private var container = DependencyContainer.shared

    var body: some Scene {
        WindowGroup {
            LeaderboardView(
                viewModel: container.leaderboardViewModel
            )
        }
    }
}
