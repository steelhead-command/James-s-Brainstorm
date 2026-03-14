import Foundation
import os.log

private let logger = Logger(subsystem: "com.jamesbrainstorms.golfcompanion", category: "PlayerProfileVM")

@MainActor
class PlayerProfileViewModel: ObservableObject {
    @Published var player: PlayerTournament
    @Published var tournament: Tournament
    @Published var historicalLeaderboards: [Leaderboard] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let leaderboardRepository: LeaderboardRepositoryProtocol
    private let historicalStatsService: HistoricalStatsServiceProtocol

    init(
        player: PlayerTournament,
        tournament: Tournament,
        leaderboardRepository: LeaderboardRepositoryProtocol,
        historicalStatsService: HistoricalStatsServiceProtocol
    ) {
        self.player = player
        self.tournament = tournament
        self.leaderboardRepository = leaderboardRepository
        self.historicalStatsService = historicalStatsService
    }

    var roundScores: [String] {
        guard let rounds = player.Rounds else { return [] }
        return rounds.sorted { $0.Number < $1.Number }.compactMap { round in
            guard let score = round.Score, let par = round.Par else { return nil }
            let toPar = score - par
            if toPar == 0 { return "E" }
            return toPar > 0 ? "+\(toPar)" : "\(toPar)"
        }
    }

    var statsItems: [(label: String, value: String)] {
        var items: [(String, String)] = []
        if let birdies = player.Birdies { items.append(("Birdies", "\(Int(birdies))")) }
        if let pars = player.Pars { items.append(("Pars", "\(Int(pars))")) }
        if let bogeys = player.Bogeys { items.append(("Bogeys", "\(Int(bogeys))")) }
        if let eagles = player.Eagles { items.append(("Eagles", "\(Int(eagles))")) }
        if let earnings = player.Earnings {
            let formatted = earnings >= 1_000_000
                ? String(format: "$%.1fM", earnings / 1_000_000)
                : String(format: "$%.0fK", earnings / 1_000)
            items.append(("Earnings", formatted))
        }
        return items
    }

    func loadHistoricalData() async {
        isLoading = true
        errorMessage = nil

        do {
            // Fetch historical leaderboards for the same tournament from past seasons
            let pastTournamentIds = (1...3).map { tournament.TournamentID - $0 * 1000 }
                .filter { $0 > 0 }
            historicalLeaderboards = try await leaderboardRepository.fetchHistoricalLeaderboards(tournamentIds: pastTournamentIds)
            logger.debug("Loaded \(self.historicalLeaderboards.count) historical leaderboards")
        } catch {
            logger.error("Failed to load historical data: \(error.localizedDescription)")
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}
