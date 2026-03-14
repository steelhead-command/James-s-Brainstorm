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

    private let tournamentRepository: TournamentRepositoryProtocol?
    private let leaderboardRepository: LeaderboardRepositoryProtocol?
    private let detectionService: TournamentDetectionServiceProtocol?
    private let espnRepository: ESPNRepositoryProtocol?
    private var espnTour: GolfTour?
    private var espnEventId: String?

    /// Legacy initializer for SportsData.io flow
    init(
        tournamentRepository: TournamentRepositoryProtocol,
        leaderboardRepository: LeaderboardRepositoryProtocol,
        detectionService: TournamentDetectionServiceProtocol
    ) {
        self.tournamentRepository = tournamentRepository
        self.leaderboardRepository = leaderboardRepository
        self.detectionService = detectionService
        self.espnRepository = nil
        self.espnTour = nil
        self.espnEventId = nil
    }

    /// ESPN-based initializer for multi-tour flow
    init(
        espnRepository: ESPNRepositoryProtocol,
        tour: GolfTour,
        eventId: String,
        tournament: Tournament
    ) {
        self.espnRepository = espnRepository
        self.espnTour = tour
        self.espnEventId = eventId
        self.tournament = tournament
        self.tournamentRepository = nil
        self.leaderboardRepository = nil
        self.detectionService = nil
    }

    func loadCurrentTournament() async {
        // ESPN-based flow
        if let espnRepository, let tour = espnTour, let eventId = espnEventId {
            await loadESPNLeaderboard(repository: espnRepository, tour: tour, eventId: eventId)
            return
        }

        // Legacy SportsData.io flow
        guard let tournamentRepository, let detectionService else { return }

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

    private func loadESPNLeaderboard(repository: ESPNRepositoryProtocol, tour: GolfTour, eventId: String) async {
        isLoading = true
        errorMessage = nil

        do {
            let leaderboard = try await repository.fetchLeaderboard(tour: tour, eventId: eventId)
            tournament = leaderboard.Tournament
            players = leaderboard.Players.sorted { (lhs, rhs) in
                (lhs.Rank ?? Int.max) < (rhs.Rank ?? Int.max)
            }
            logger.debug("ESPN leaderboard loaded: \(self.players.count) players")
        } catch {
            logger.error("Failed to load ESPN leaderboard: \(error.localizedDescription)")
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func refreshLeaderboard() async {
        // ESPN refresh
        if let espnRepository, let tour = espnTour, let eventId = espnEventId {
            await loadESPNLeaderboard(repository: espnRepository, tour: tour, eventId: eventId)
            return
        }

        // Legacy refresh
        guard let tournament, let leaderboardRepository else { return }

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
