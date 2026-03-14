import XCTest
@testable import GolfCompanion

// MARK: - Mock Repositories

class MockTournamentRepository: TournamentRepositoryProtocol {
    var mockSeason: Int = 2026
    var mockTournaments: [Tournament] = []
    var mockCurrentTournament: Tournament?
    var mockError: Error?
    var detectCallCount = 0
    var fetchSeasonCallCount = 0
    var fetchTournamentsCallCount = 0

    func fetchCurrentSeason() async throws -> Int {
        fetchSeasonCallCount += 1
        if let error = mockError { throw error }
        return mockSeason
    }

    func fetchTournaments(season: Int) async throws -> [Tournament] {
        fetchTournamentsCallCount += 1
        if let error = mockError { throw error }
        return mockTournaments
    }

    func detectCurrentTournament() async throws -> Tournament? {
        detectCallCount += 1
        if let error = mockError { throw error }
        return mockCurrentTournament
    }
}

class MockLeaderboardRepository: LeaderboardRepositoryProtocol {
    var mockLeaderboard: Leaderboard?
    var mockHistoricalLeaderboards: [Leaderboard] = []
    var mockError: Error?
    var fetchCallCount = 0

    func fetchLeaderboard(tournamentId: Int) async throws -> Leaderboard {
        fetchCallCount += 1
        if let error = mockError { throw error }
        guard let leaderboard = mockLeaderboard else { throw NetworkError.noData }
        return leaderboard
    }

    func fetchHistoricalLeaderboards(tournamentIds: [Int]) async throws -> [Leaderboard] {
        if let error = mockError { throw error }
        return mockHistoricalLeaderboards
    }
}

// MARK: - Tests

@MainActor
final class LeaderboardViewModelTests: XCTestCase {

    private var sut: LeaderboardViewModel!
    private var mockTournamentRepo: MockTournamentRepository!
    private var mockLeaderboardRepo: MockLeaderboardRepository!
    private var mockDetection: MockTournamentDetectionService!

    override func setUp() {
        super.setUp()
        mockTournamentRepo = MockTournamentRepository()
        mockLeaderboardRepo = MockLeaderboardRepository()
        mockDetection = MockTournamentDetectionService()
        sut = LeaderboardViewModel(
            tournamentRepository: mockTournamentRepo,
            leaderboardRepository: mockLeaderboardRepo,
            detectionService: mockDetection
        )
    }

    override func tearDown() {
        sut = nil
        mockTournamentRepo = nil
        mockLeaderboardRepo = nil
        mockDetection = nil
        super.tearDown()
    }

    // MARK: - Load Tournament

    func test_loadCurrentTournament_withActiveTournament_setsPlayers() async {
        let tournament = makeTournament(id: 1, name: "Masters", start: "2026-04-09T00:00:00", end: "2026-04-12T00:00:00")
        mockTournamentRepo.mockCurrentTournament = tournament

        let player1 = makePlayerTournament(playerTournamentID: 1, rank: 2, totalScore: -3)
        let player2 = makePlayerTournament(playerTournamentID: 2, rank: 1, totalScore: -5)
        mockLeaderboardRepo.mockLeaderboard = Leaderboard(Tournament: tournament, Players: [player1, player2])

        await sut.loadCurrentTournament()

        XCTAssertNotNil(sut.tournament)
        XCTAssertEqual(sut.players.count, 2)
        XCTAssertEqual(sut.players.first?.Rank, 1, "Players should be sorted by rank")
        XCTAssertFalse(sut.isLoading)
        XCTAssertNil(sut.errorMessage)
    }

    func test_loadCurrentTournament_noActiveTournament_showsNoTournamentMessage() async {
        mockTournamentRepo.mockCurrentTournament = nil
        mockTournamentRepo.mockTournaments = [
            makeTournament(id: 2, name: "US Open", start: "2026-06-18T00:00:00", end: "2026-06-21T00:00:00")
        ]

        await sut.loadCurrentTournament()

        XCTAssertNil(sut.tournament)
        XCTAssertTrue(sut.players.isEmpty)
        XCTAssertNotNil(sut.noTournamentMessage)
    }

    func test_loadCurrentTournament_networkError_setsErrorMessage() async {
        mockTournamentRepo.mockError = NetworkError.httpError(statusCode: 500)

        await sut.loadCurrentTournament()

        XCTAssertNotNil(sut.errorMessage)
        XCTAssertFalse(sut.isLoading)
    }

    // MARK: - Toggle Expansion

    func test_togglePlayerExpansion_expandsPlayer() {
        sut.togglePlayerExpansion(id: 42)
        XCTAssertEqual(sut.expandedPlayerID, 42)
    }

    func test_togglePlayerExpansion_collapsesIfAlreadyExpanded() {
        sut.togglePlayerExpansion(id: 42)
        sut.togglePlayerExpansion(id: 42)
        XCTAssertNil(sut.expandedPlayerID)
    }

    func test_togglePlayerExpansion_switchesToDifferentPlayer() {
        sut.togglePlayerExpansion(id: 42)
        sut.togglePlayerExpansion(id: 99)
        XCTAssertEqual(sut.expandedPlayerID, 99)
    }

    // MARK: - Refresh

    func test_refreshLeaderboard_withoutTournament_doesNothing() async {
        sut.tournament = nil
        await sut.refreshLeaderboard()
        XCTAssertEqual(mockLeaderboardRepo.fetchCallCount, 0)
    }

    func test_refreshLeaderboard_withTournament_updatesPlayers() async {
        let tournament = makeTournament(id: 1, name: "Masters", start: "2026-04-09T00:00:00", end: "2026-04-12T00:00:00")
        sut.tournament = tournament

        let player = makePlayerTournament(rank: 1, totalScore: -10)
        mockLeaderboardRepo.mockLeaderboard = Leaderboard(Tournament: tournament, Players: [player])

        await sut.refreshLeaderboard()

        XCTAssertEqual(sut.players.count, 1)
        XCTAssertEqual(mockLeaderboardRepo.fetchCallCount, 1)
    }
}
