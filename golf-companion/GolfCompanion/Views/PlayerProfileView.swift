import SwiftUI

struct PlayerProfileView: View {
    @ObservedObject var viewModel: PlayerProfileViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: GolfTheme.paddingMedium) {
                playerHeader
                tournamentStatsCard
                courseHistorySection

                if !viewModel.historicalLeaderboards.isEmpty {
                    NavigationLink {
                        HoleByHoleView(
                            viewModel: DependencyContainer.shared.holeByHoleViewModel(
                                for: viewModel.player,
                                historicalLeaderboards: viewModel.historicalLeaderboards
                            )
                        )
                    } label: {
                        HStack {
                            Image(systemName: "map")
                            Text("Hole by Hole Analysis")
                        }
                        .font(GolfTheme.playerName)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(GolfTheme.paddingSmall + 4)
                        .background(GolfTheme.golfGreen)
                        .cornerRadius(GolfTheme.cornerRadius)
                    }
                }
            }
            .padding(GolfTheme.paddingMedium)
        }
        .background(GolfTheme.creamBackground.ignoresSafeArea())
        .navigationTitle(viewModel.player.Name ?? "Player")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadHistoricalData()
        }
    }

    private var playerHeader: some View {
        HStack(spacing: GolfTheme.paddingMedium) {
            // Photo placeholder
            Circle()
                .fill(GolfTheme.golfGreen.opacity(0.2))
                .frame(width: 60, height: 60)
                .overlay {
                    Image(systemName: "person.fill")
                        .foregroundColor(GolfTheme.golfGreen)
                        .font(.title2)
                }

            VStack(alignment: .leading, spacing: 4) {
                Text(viewModel.player.Name ?? "Unknown")
                    .font(GolfTheme.sectionHeader)
                    .foregroundColor(GolfTheme.darkText)

                HStack(spacing: GolfTheme.paddingSmall) {
                    NationalityFlag(countryCode: viewModel.player.Country)
                    if let country = viewModel.player.Country {
                        Text(country)
                            .font(GolfTheme.caption)
                            .foregroundColor(GolfTheme.parGray)
                    }
                }

                Text(viewModel.player.formattedScore)
                    .font(GolfTheme.score)
                    .foregroundColor(GolfTheme.scoreColor(forFormatted: viewModel.player.formattedScore))
            }

            Spacer()
        }
        .padding(GolfTheme.paddingMedium)
        .background(GolfTheme.cardBackground)
        .cornerRadius(GolfTheme.cardCornerRadius)
        .shadow(color: GolfTheme.cardShadow, radius: 4, y: 2)
    }

    private var tournamentStatsCard: some View {
        VStack(alignment: .leading, spacing: GolfTheme.paddingSmall) {
            Text("Tournament Stats")
                .font(GolfTheme.sectionHeader)
                .foregroundColor(GolfTheme.darkText)

            // Round scores
            if !viewModel.roundScores.isEmpty {
                HStack(spacing: GolfTheme.paddingMedium) {
                    ForEach(Array(viewModel.roundScores.enumerated()), id: \.offset) { index, score in
                        VStack(spacing: 4) {
                            Text("R\(index + 1)")
                                .font(GolfTheme.caption)
                                .foregroundColor(GolfTheme.parGray)
                            Text(score)
                                .font(GolfTheme.statValue)
                                .foregroundColor(GolfTheme.scoreColor(forFormatted: score))
                        }
                    }
                }
            }

            // Stats grid
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible()),
            ], spacing: GolfTheme.paddingSmall) {
                ForEach(viewModel.statsItems, id: \.label) { item in
                    VStack(spacing: 4) {
                        Text(item.value)
                            .font(GolfTheme.statValue)
                            .foregroundColor(GolfTheme.darkText)
                        Text(item.label)
                            .font(GolfTheme.caption)
                            .foregroundColor(GolfTheme.parGray)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(GolfTheme.paddingMedium)
        .background(GolfTheme.cardBackground)
        .cornerRadius(GolfTheme.cardCornerRadius)
        .shadow(color: GolfTheme.cardShadow, radius: 4, y: 2)
    }

    private var courseHistorySection: some View {
        VStack(alignment: .leading, spacing: GolfTheme.paddingSmall) {
            Text("Course History")
                .font(GolfTheme.sectionHeader)
                .foregroundColor(GolfTheme.darkText)

            if viewModel.isLoading {
                ProgressView()
            } else if viewModel.historicalLeaderboards.isEmpty {
                Text("No historical data available")
                    .font(GolfTheme.caption)
                    .foregroundColor(GolfTheme.parGray)
            } else {
                ForEach(viewModel.historicalLeaderboards, id: \.Tournament.TournamentID) { leaderboard in
                    if let playerEntry = leaderboard.Players.first(where: { $0.PlayerID == viewModel.player.PlayerID }) {
                        HStack {
                            Text("\(leaderboard.Tournament.Season)")
                                .font(GolfTheme.statValue)
                                .foregroundColor(GolfTheme.darkText)
                            Spacer()
                            if let rank = playerEntry.Rank {
                                Text("T\(rank)")
                                    .font(GolfTheme.statValue)
                                    .foregroundColor(GolfTheme.parGray)
                            }
                            Text(playerEntry.formattedScore)
                                .font(GolfTheme.score)
                                .foregroundColor(GolfTheme.scoreColor(forFormatted: playerEntry.formattedScore))
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
        .padding(GolfTheme.paddingMedium)
        .background(GolfTheme.cardBackground)
        .cornerRadius(GolfTheme.cardCornerRadius)
        .shadow(color: GolfTheme.cardShadow, radius: 4, y: 2)
    }
}
