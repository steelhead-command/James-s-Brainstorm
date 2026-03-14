import XCTest
@testable import GolfCompanion

// MARK: - Mock ESPN Repository

class MockESPNRepository: ESPNRepositoryProtocol {
    var mockEvents: [ESPNEvent] = []
    var mockLeaderboard: Leaderboard?
    var mockError: Error?
    var fetchTournamentsCallCount = 0
    var fetchLeaderboardCallCount = 0

    func fetchTournaments(tour: GolfTour) async throws -> [ESPNEvent] {
        fetchTournamentsCallCount += 1
        if let error = mockError { throw error }
        return mockEvents
    }

    func fetchLeaderboard(tour: GolfTour, eventId: String) async throws -> Leaderboard {
        fetchLeaderboardCallCount += 1
        if let error = mockError { throw error }
        guard let leaderboard = mockLeaderboard else { throw NetworkError.noData }
        return leaderboard
    }
}

// MARK: - ESPN Test Helpers

func makeESPNEvent(
    id: String = "401811937",
    name: String = "THE PLAYERS Championship",
    state: String = "in",
    completed: Bool = false,
    detail: String? = "Round 3 - In Progress"
) -> ESPNEvent {
    ESPNEvent(
        id: id,
        name: name,
        shortName: nil,
        status: ESPNEventStatus(
            type: ESPNEventStatus.ESPNStatusType(
                id: nil,
                description: nil,
                detail: detail,
                state: state,
                completed: completed
            )
        ),
        competitions: [
            ESPNCompetition(
                id: id,
                competitors: nil,
                venue: ESPNCompetition.ESPNVenue(
                    fullName: "TPC Sawgrass",
                    address: ESPNCompetition.ESPNVenue.ESPNAddress(
                        city: "Ponte Vedra Beach",
                        state: "FL",
                        country: "US"
                    )
                ),
                status: nil,
                startDate: "2026-03-12T00:00:00Z"
            )
        ],
        season: ESPNEvent.ESPNSeason(year: 2026, displayName: "2026")
    )
}

// MARK: - Tests

@MainActor
final class TournamentListViewModelTests: XCTestCase {

    private var sut: TournamentListViewModel!
    private var mockRepo: MockESPNRepository!

    override func setUp() {
        super.setUp()
        mockRepo = MockESPNRepository()
        sut = TournamentListViewModel(espnRepository: mockRepo)
    }

    override func tearDown() {
        sut = nil
        mockRepo = nil
        super.tearDown()
    }

    func test_loadTournaments_setsItems() async {
        mockRepo.mockEvents = [
            makeESPNEvent(id: "1", name: "Masters", state: "post"),
            makeESPNEvent(id: "2", name: "US Open", state: "pre"),
            makeESPNEvent(id: "3", name: "PGA Championship", state: "in")
        ]

        await sut.loadTournaments()

        XCTAssertEqual(sut.tournaments.count, 3)
        XCTAssertFalse(sut.isLoading)
        XCTAssertNil(sut.errorMessage)
    }

    func test_loadTournaments_sortsLiveFirst() async {
        mockRepo.mockEvents = [
            makeESPNEvent(id: "1", name: "Completed", state: "post"),
            makeESPNEvent(id: "2", name: "Live", state: "in"),
            makeESPNEvent(id: "3", name: "Upcoming", state: "pre")
        ]

        await sut.loadTournaments()

        XCTAssertEqual(sut.tournaments.first?.state, .live)
    }

    func test_loadTournaments_error_setsErrorMessage() async {
        mockRepo.mockError = NetworkError.httpError(statusCode: 500)

        await sut.loadTournaments()

        XCTAssertNotNil(sut.errorMessage)
        XCTAssertTrue(sut.tournaments.isEmpty)
        XCTAssertFalse(sut.isLoading)
    }

    func test_selectTour_switchesTourAndLoads() async {
        mockRepo.mockEvents = [
            makeESPNEvent(id: "1", name: "LIV Event", state: "in")
        ]

        await sut.selectTour(.liv)

        XCTAssertEqual(sut.selectedTour, .liv)
        XCTAssertEqual(sut.tournaments.count, 1)
    }

    func test_selectTour_usesCache() async {
        mockRepo.mockEvents = [makeESPNEvent()]

        // Load PGA first
        await sut.loadTournaments()
        XCTAssertEqual(mockRepo.fetchTournamentsCallCount, 1)

        // Switch away and back — should use cache
        mockRepo.mockEvents = []
        await sut.selectTour(.lpga)
        await sut.selectTour(.pga)

        // PGA should still have 1 tournament (from cache)
        XCTAssertEqual(sut.tournaments.count, 1)
    }

    func test_refresh_clearsCache() async {
        mockRepo.mockEvents = [makeESPNEvent()]
        await sut.loadTournaments()

        mockRepo.mockEvents = [makeESPNEvent(), makeESPNEvent(id: "2", name: "Second")]
        await sut.refresh()

        XCTAssertEqual(sut.tournaments.count, 2)
    }

    func test_defaultTour_isPGA() {
        XCTAssertEqual(sut.selectedTour, .pga)
    }
}
