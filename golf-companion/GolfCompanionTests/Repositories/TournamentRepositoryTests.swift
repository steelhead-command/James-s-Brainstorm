import XCTest
@testable import GolfCompanion

@MainActor
final class TournamentRepositoryTests: XCTestCase {

    private var mockClient: MockNetworkClient!
    private var cache: GolfCache!
    private var detectionService: MockTournamentDetectionService!

    override func setUp() {
        super.setUp()
        mockClient = MockNetworkClient()
        cache = GolfCache()
        detectionService = MockTournamentDetectionService()
    }

    override func tearDown() {
        mockClient = nil
        cache = nil
        detectionService = nil
        super.tearDown()
    }

    // MARK: - fetchCurrentSeason

    func test_fetchCurrentSeason_returnsSeasonFromNetwork() async throws {
        // FetchCurrentSeasonRequest returns Int
        mockClient.mockResponses = [2026 as Int]

        let repo = TournamentRepository(networkClient: mockClient, cache: cache, detectionService: detectionService)
        let season = try await repo.fetchCurrentSeason()

        XCTAssertEqual(season, 2026)
        XCTAssertEqual(mockClient.executeCallCount, 1)
    }

    func test_fetchCurrentSeason_cachedOnSecondCall() async throws {
        mockClient.mockResponses = [2026 as Int]

        let repo = TournamentRepository(networkClient: mockClient, cache: cache, detectionService: detectionService)

        let first = try await repo.fetchCurrentSeason()
        XCTAssertEqual(first, 2026)
        XCTAssertEqual(mockClient.executeCallCount, 1)

        // Second call should use cache — no additional network call
        let second = try await repo.fetchCurrentSeason()
        XCTAssertEqual(second, 2026)
        XCTAssertEqual(mockClient.executeCallCount, 1, "Second call should use cache, not network")
    }

    func test_fetchCurrentSeason_networkError_throws() async {
        mockClient.mockError = NetworkError.httpError(statusCode: 500)

        let repo = TournamentRepository(networkClient: mockClient, cache: cache, detectionService: detectionService)

        do {
            _ = try await repo.fetchCurrentSeason()
            XCTFail("Expected error to be thrown")
        } catch {
            XCTAssertTrue(error is NetworkError)
        }
    }

    // MARK: - fetchTournaments

    func test_fetchTournaments_returnsTournamentsFromNetwork() async throws {
        let tournaments = [
            makeTournament(id: 1, name: "The Masters", start: "2026-04-09T00:00:00", end: "2026-04-12T00:00:00"),
            makeTournament(id: 2, name: "PGA Championship", start: "2026-05-14T00:00:00", end: "2026-05-17T00:00:00"),
        ]
        mockClient.mockResponses = [tournaments]

        let repo = TournamentRepository(networkClient: mockClient, cache: cache, detectionService: detectionService)
        let result = try await repo.fetchTournaments(season: 2026)

        XCTAssertEqual(result.count, 2)
        XCTAssertEqual(result[0].Name, "The Masters")
        XCTAssertEqual(result[1].Name, "PGA Championship")
    }

    func test_fetchTournaments_cachedOnSecondCall() async throws {
        let tournaments = [
            makeTournament(id: 1, name: "The Masters", start: "2026-04-09T00:00:00", end: "2026-04-12T00:00:00"),
        ]
        mockClient.mockResponses = [tournaments]

        let repo = TournamentRepository(networkClient: mockClient, cache: cache, detectionService: detectionService)

        let first = try await repo.fetchTournaments(season: 2026)
        XCTAssertEqual(first.count, 1)
        XCTAssertEqual(mockClient.executeCallCount, 1)

        let second = try await repo.fetchTournaments(season: 2026)
        XCTAssertEqual(second.count, 1)
        XCTAssertEqual(mockClient.executeCallCount, 1, "Second call should use cache")
    }

    // MARK: - detectCurrentTournament

    func test_detectCurrentTournament_flowsCorrectly() async throws {
        let activeTournament = makeTournament(
            id: 42,
            name: "Current Tournament",
            start: "2026-04-09T00:00:00",
            end: "2026-04-12T00:00:00"
        )

        let tournaments = [activeTournament]

        // Mock: fetchCurrentSeason returns 2026, fetchTournaments returns tournaments list
        mockClient.mockResponses = [2026 as Int, tournaments]
        detectionService.mockResult = activeTournament

        let repo = TournamentRepository(networkClient: mockClient, cache: cache, detectionService: detectionService)
        let result = try await repo.detectCurrentTournament()

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.TournamentID, 42)
        XCTAssertEqual(result?.Name, "Current Tournament")
    }

    func test_detectCurrentTournament_noActiveTournament_returnsNil() async throws {
        let tournaments = [
            makeTournament(id: 1, name: "Past Event", start: "2020-01-01T00:00:00", end: "2020-01-04T00:00:00"),
        ]

        mockClient.mockResponses = [2026 as Int, tournaments]
        detectionService.mockResult = nil

        let repo = TournamentRepository(networkClient: mockClient, cache: cache, detectionService: detectionService)
        let result = try await repo.detectCurrentTournament()

        XCTAssertNil(result, "No tournament should be active for dates far in the past")
    }
}
