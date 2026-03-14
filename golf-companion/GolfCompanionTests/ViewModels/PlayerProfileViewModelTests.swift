import XCTest
@testable import GolfCompanion

@MainActor
final class PlayerProfileViewModelTests: XCTestCase {

    private var sut: PlayerProfileViewModel!
    private var mockLeaderboardRepo: MockLeaderboardRepository!

    override func setUp() {
        super.setUp()
        mockLeaderboardRepo = MockLeaderboardRepository()

        let player = makePlayerTournament(
            playerTournamentID: 1,
            playerID: 100,
            name: "Tiger Woods",
            rank: 1,
            totalScore: -5
        )
        let tournament = makeTournament(id: 1, name: "Masters", start: "2026-04-09T00:00:00", end: "2026-04-12T00:00:00")

        sut = PlayerProfileViewModel(
            player: player,
            tournament: tournament,
            leaderboardRepository: mockLeaderboardRepo,
            historicalStatsService: HistoricalStatsService(
                calculator: ScoreLikelihoodCalculator(),
                strokeLossAnalyzer: StrokeLossAnalyzer()
            )
        )
    }

    override func tearDown() {
        sut = nil
        mockLeaderboardRepo = nil
        super.tearDown()
    }

    func test_statsItems_containsBirdiesAndBogeys() {
        let labels = sut.statsItems.map(\.label)
        XCTAssertTrue(labels.contains("Birdies"))
        XCTAssertTrue(labels.contains("Bogeys"))
    }

    func test_loadHistoricalData_setsHistoricalLeaderboards() async {
        let historicalLeaderboard = makeLeaderboard(tournamentID: 999, tournamentName: "Past Masters")
        mockLeaderboardRepo.mockHistoricalLeaderboards = [historicalLeaderboard]

        await sut.loadHistoricalData()

        XCTAssertEqual(sut.historicalLeaderboards.count, 1)
        XCTAssertFalse(sut.isLoading)
    }

    func test_loadHistoricalData_error_setsErrorMessage() async {
        mockLeaderboardRepo.mockError = NetworkError.httpError(statusCode: 500)

        await sut.loadHistoricalData()

        XCTAssertNotNil(sut.errorMessage)
        XCTAssertFalse(sut.isLoading)
    }
}
