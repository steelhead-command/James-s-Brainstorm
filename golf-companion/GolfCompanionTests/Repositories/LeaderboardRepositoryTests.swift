import XCTest
@testable import GolfCompanion

@MainActor
final class LeaderboardRepositoryTests: XCTestCase {

    private var mockClient: MockNetworkClient!
    private var cache: GolfCache!

    override func setUp() {
        super.setUp()
        mockClient = MockNetworkClient()
        cache = GolfCache()
    }

    override func tearDown() {
        mockClient = nil
        cache = nil
        super.tearDown()
    }

    // MARK: - fetchLeaderboard

    func test_fetchLeaderboard_returnsLeaderboardFromNetwork() async throws {
        let leaderboard = makeLeaderboard(
            tournamentID: 1,
            tournamentName: "The Masters",
            players: [
                makePlayerTournament(playerTournamentID: 1, playerID: 100, tournamentID: 1, name: "Tiger Woods", rank: 1, totalScore: -10),
                makePlayerTournament(playerTournamentID: 2, playerID: 101, tournamentID: 1, name: "Rory McIlroy", rank: 2, totalScore: -8),
            ]
        )
        mockClient.mockResponses = [leaderboard]

        let repo = LeaderboardRepository(networkClient: mockClient, cache: cache)
        let result = try await repo.fetchLeaderboard(tournamentId: 1)

        XCTAssertEqual(result.Tournament.TournamentID, 1)
        XCTAssertEqual(result.Players.count, 2)
        XCTAssertEqual(result.Players[0].Name, "Tiger Woods")
        XCTAssertEqual(result.Players[1].Name, "Rory McIlroy")
    }

    func test_fetchLeaderboard_alwaysHitsNetwork() async throws {
        // fetchLeaderboard is NOT cached in the current implementation
        let leaderboard = makeLeaderboard(tournamentID: 1, tournamentName: "The Masters")
        mockClient.mockResponses = [leaderboard, leaderboard]

        let repo = LeaderboardRepository(networkClient: mockClient, cache: cache)

        _ = try await repo.fetchLeaderboard(tournamentId: 1)
        XCTAssertEqual(mockClient.executeCallCount, 1)

        _ = try await repo.fetchLeaderboard(tournamentId: 1)
        XCTAssertEqual(mockClient.executeCallCount, 2, "fetchLeaderboard should always hit network (not cached)")
    }

    func test_fetchLeaderboard_networkError_throws() async {
        mockClient.mockError = NetworkError.httpError(statusCode: 404)

        let repo = LeaderboardRepository(networkClient: mockClient, cache: cache)

        do {
            _ = try await repo.fetchLeaderboard(tournamentId: 1)
            XCTFail("Expected error to be thrown")
        } catch {
            XCTAssertTrue(error is NetworkError)
        }
    }

    // MARK: - fetchHistoricalLeaderboards

    func test_fetchHistoricalLeaderboards_fetchesAllAndCaches() async throws {
        let lb1 = makeLeaderboard(tournamentID: 1, tournamentName: "Event 1")
        let lb2 = makeLeaderboard(tournamentID: 2, tournamentName: "Event 2")
        let lb3 = makeLeaderboard(tournamentID: 3, tournamentName: "Event 3")
        mockClient.mockResponses = [lb1, lb2, lb3]

        let repo = LeaderboardRepository(networkClient: mockClient, cache: cache)
        let results = try await repo.fetchHistoricalLeaderboards(tournamentIds: [1, 2, 3])

        XCTAssertEqual(results.count, 3)
        XCTAssertEqual(mockClient.executeCallCount, 3, "Three unique IDs should each hit the network once")
    }

    func test_fetchHistoricalLeaderboards_cachedResultsOnSecondCall() async throws {
        let lb1 = makeLeaderboard(tournamentID: 1, tournamentName: "Event 1")
        let lb2 = makeLeaderboard(tournamentID: 2, tournamentName: "Event 2")
        mockClient.mockResponses = [lb1, lb2]

        let repo = LeaderboardRepository(networkClient: mockClient, cache: cache)

        // First call — fetches from network and caches
        let first = try await repo.fetchHistoricalLeaderboards(tournamentIds: [1, 2])
        XCTAssertEqual(first.count, 2)
        XCTAssertEqual(mockClient.executeCallCount, 2)

        // Second call — should use cache (no more mock responses needed)
        let second = try await repo.fetchHistoricalLeaderboards(tournamentIds: [1, 2])
        XCTAssertEqual(second.count, 2)
        XCTAssertEqual(mockClient.executeCallCount, 2, "All should be cached after first fetch")
    }

    func test_fetchHistoricalLeaderboards_emptyIDs_returnsEmptyArray() async throws {
        let repo = LeaderboardRepository(networkClient: mockClient, cache: cache)
        let results = try await repo.fetchHistoricalLeaderboards(tournamentIds: [])

        XCTAssertTrue(results.isEmpty)
        XCTAssertEqual(mockClient.executeCallCount, 0)
    }

    func test_fetchHistoricalLeaderboards_partialCache_onlyFetchesMissing() async throws {
        let lb1 = makeLeaderboard(tournamentID: 1, tournamentName: "Event 1")
        let lb2 = makeLeaderboard(tournamentID: 2, tournamentName: "Event 2")
        mockClient.mockResponses = [lb1, lb2]

        let repo = LeaderboardRepository(networkClient: mockClient, cache: cache)

        // Pre-fetch one via historical (which caches)
        _ = try await repo.fetchHistoricalLeaderboards(tournamentIds: [1])
        XCTAssertEqual(mockClient.executeCallCount, 1)

        // Now fetch both — ID 1 should be cached, only ID 2 hits network
        let results = try await repo.fetchHistoricalLeaderboards(tournamentIds: [1, 2])
        XCTAssertEqual(results.count, 2)
        XCTAssertEqual(mockClient.executeCallCount, 2, "Only tournament ID 2 should hit the network (ID 1 was cached)")
    }
}
