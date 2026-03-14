import Foundation
import os.log

private let logger = Logger(subsystem: "com.jamesbrainstorms.golfcompanion", category: "LeaderboardVM")

@MainActor
class LeaderboardViewModel: ObservableObject {
    @Published var tournament: Tournament?
    @Published var players: [PlayerTournament] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var expandedPlayerID: Int?
    @Published var noTournamentMessage: String?

    private let tournamentRepository: TournamentRepositoryProtocol
    private let leaderboardRepository: LeaderboardRepositoryProtocol
    private let detectionService: TournamentDetectionServiceProtocol

    init(
        tournamentRepository: TournamentRepositoryProtocol,
        leaderboardRepository: LeaderboardRepositoryProtocol,
        detectionService: TournamentDetectionServiceProtocol
    ) {
        self.tournamentRepository = tournamentRepository
        self.leaderboardRepository = leaderboardRepository
        self.detectionService = detectionService
    }

    func loadCurrentTournament() async {
        isLoading = true
        errorMessage = nil
        noTournamentMessage = nil

        do {
            let detected = try await tournamentRepository.detectCurrentTournament()

            if let detected {
                tournament = detected
                await refreshLeaderboard()
            } else {
                let season = try await tournamentRepository.fetchCurrentSeason()
                let tournaments = try await tournamentRepository.fetchTournaments(season: season)
                let next = detectionService.findNextTournament(from: tournaments, after: Date())

                if let next {
                    noTournamentMessage = "No tournament in progress. Next up: \(next.Name)"
                } else {
                    noTournamentMessage = "No upcoming tournaments found."
                }
                tournament = nil
                players = []
            }
        } catch {
            logger.error("Failed to load tournament: \(error.localizedDescription)")
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func refreshLeaderboard() async {
        guard let tournament else { return }

        do {
            let leaderboard = try await leaderboardRepository.fetchLeaderboard(tournamentId: tournament.TournamentID)
            players = leaderboard.Players.sorted { (lhs, rhs) in
                (lhs.Rank ?? Int.max) < (rhs.Rank ?? Int.max)
            }
            logger.debug("Refreshed leaderboard with \(self.players.count) players")
        } catch {
            logger.error("Failed to refresh leaderboard: \(error.localizedDescription)")
            errorMessage = error.localizedDescription
        }
    }

    func togglePlayerExpansion(id: Int) {
        if expandedPlayerID == id {
            expandedPlayerID = nil
        } else {
            expandedPlayerID = id
        }
    }
}
