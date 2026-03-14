import SwiftUI

struct LeaderboardView: View {
    @ObservedObject var viewModel: LeaderboardViewModel

    var body: some View {
        NavigationStack {
            ZStack {
                GolfTheme.creamBackground.ignoresSafeArea()

                if viewModel.isLoading && viewModel.players.isEmpty {
                    ProgressView("Loading tournament...")
                        .foregroundColor(GolfTheme.darkText)
                } else if let message = viewModel.noTournamentMessage {
                    noTournamentView(message: message)
                } else if let error = viewModel.errorMessage, viewModel.players.isEmpty {
                    errorView(message: error)
                } else {
                    leaderboardContent
                }
            }
            .navigationTitle("Leaderboard")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(GolfTheme.golfGreen, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .task {
            await viewModel.loadCurrentTournament()
        }
    }

    private var leaderboardContent: some View {
        ScrollView {
            VStack(spacing: 0) {
                if let tournament = viewModel.tournament {
                    TournamentHeader(tournament: tournament)
                        .padding(.horizontal, GolfTheme.paddingMedium)
                        .padding(.top, GolfTheme.paddingSmall)
                }

                LazyVStack(spacing: 1) {
                    ForEach(viewModel.players, id: \.PlayerTournamentID) { player in
                        let isExpanded = viewModel.expandedPlayerID == player.PlayerTournamentID

                        PlayerRow(
                            player: player,
                            isExpanded: isExpanded,
                            onTap: { viewModel.togglePlayerExpansion(id: player.PlayerTournamentID) }
                        )

                        if isExpanded, let tournament = viewModel.tournament {
                            NavigationLink {
                                PlayerProfileView(
                                    viewModel: DependencyContainer.shared.playerProfileViewModel(
                                        for: player,
                                        tournament: tournament
                                    )
                                )
                            } label: {
                                Text("View Full Profile")
                                    .font(GolfTheme.statLabel)
                                    .foregroundColor(GolfTheme.golfGreen)
                                    .padding(.vertical, GolfTheme.paddingSmall)
                            }
                            .background(GolfTheme.cardBackground)
                        }
                    }
                }
                .padding(.top, GolfTheme.paddingSmall)
            }
        }
        .refreshable {
            await viewModel.refreshLeaderboard()
        }
    }

    private func noTournamentView(message: String) -> some View {
        VStack(spacing: GolfTheme.paddingMedium) {
            Image(systemName: "flag.fill")
                .font(.system(size: 48))
                .foregroundColor(GolfTheme.golfGreen)
            Text(message)
                .font(GolfTheme.playerName)
                .foregroundColor(GolfTheme.darkText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, GolfTheme.paddingLarge)
        }
    }

    private func errorView(message: String) -> some View {
        VStack(spacing: GolfTheme.paddingMedium) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 48))
                .foregroundColor(.orange)
            Text(message)
                .font(GolfTheme.caption)
                .foregroundColor(GolfTheme.parGray)
                .multilineTextAlignment(.center)

            Button("Retry") {
                Task { await viewModel.loadCurrentTournament() }
            }
            .foregroundColor(GolfTheme.golfGreen)
        }
        .padding(GolfTheme.paddingLarge)
    }
}
