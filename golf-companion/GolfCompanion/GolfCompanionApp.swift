import SwiftUI

@main
struct GolfCompanionApp: App {
    @StateObject private var container = DependencyContainer.shared

    var body: some Scene {
        WindowGroup {
            TournamentListView(
                viewModel: container.tournamentListViewModel
            )
        }
    }
}
