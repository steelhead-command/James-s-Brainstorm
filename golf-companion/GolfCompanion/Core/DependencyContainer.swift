import SwiftUI

@MainActor
class DependencyContainer: ObservableObject {
    static let shared = DependencyContainer()

    // MARK: - Network

    lazy var networkClient: NetworkClient = {
        NetworkClient()
    }()

    // MARK: - Cache

    lazy var golfCache: GolfCache = {
        GolfCache()
    }()

    // MARK: - Services

    lazy var tournamentDetectionService: TournamentDetectionService = {
        TournamentDetectionService()
    }()

    lazy var scoreLikelihoodCalculator: ScoreLikelihoodCalculator = {
        ScoreLikelihoodCalculator()
    }()

    lazy var strokeLossAnalyzer: StrokeLossAnalyzer = {
        StrokeLossAnalyzer()
    }()

    lazy var historicalStatsService: HistoricalStatsService = {
        HistoricalStatsService(
            calculator: scoreLikelihoodCalculator,
            strokeLossAnalyzer: strokeLossAnalyzer
        )
    }()

    // MARK: - Repositories

    lazy var tournamentRepository: TournamentRepository = {
        TournamentRepository(
            networkClient: networkClient,
            cache: golfCache,
            detectionService: tournamentDetectionService
        )
    }()

    lazy var leaderboardRepository: LeaderboardRepository = {
        LeaderboardRepository(
            networkClient: networkClient,
            cache: golfCache
        )
    }()

    lazy var playerRepository: PlayerRepository = {
        PlayerRepository(
            networkClient: networkClient,
            cache: golfCache
        )
    }()

    lazy var espnRepository: ESPNRepository = {
        ESPNRepository(
            networkClient: networkClient,
            cache: golfCache
        )
    }()

    // MARK: - ViewModels

    lazy var tournamentListViewModel: TournamentListViewModel = {
        TournamentListViewModel(espnRepository: espnRepository)
    }()

    lazy var leaderboardViewModel: LeaderboardViewModel = {
        LeaderboardViewModel(
            tournamentRepository: tournamentRepository,
            leaderboardRepository: leaderboardRepository,
            detectionService: tournamentDetectionService
        )
    }()

    func espnLeaderboardViewModel(tour: GolfTour, eventId: String, tournament: Tournament) -> LeaderboardViewModel {
        LeaderboardViewModel(
            espnRepository: espnRepository,
            tour: tour,
            eventId: eventId,
            tournament: tournament
        )
    }

    func playerProfileViewModel(for player: PlayerTournament, tournament: Tournament) -> PlayerProfileViewModel {
        PlayerProfileViewModel(
            player: player,
            tournament: tournament,
            leaderboardRepository: leaderboardRepository,
            historicalStatsService: historicalStatsService
        )
    }

    func holeByHoleViewModel(for player: PlayerTournament, historicalLeaderboards: [Leaderboard]) -> HoleByHoleViewModel {
        HoleByHoleViewModel(
            player: player,
            historicalLeaderboards: historicalLeaderboards,
            historicalStatsService: historicalStatsService,
            strokeLossAnalyzer: strokeLossAnalyzer
        )
    }
}
