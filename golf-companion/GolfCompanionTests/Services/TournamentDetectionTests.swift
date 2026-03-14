import XCTest
@testable import GolfCompanion

final class TournamentDetectionTests: XCTestCase {

    private var sut: TournamentDetectionService!

    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: "UTC")
        return formatter
    }()

    override func setUp() {
        super.setUp()
        sut = TournamentDetectionService()
    }

    override func tearDown() {
        sut = nil
        super.tearDown()
    }

    // MARK: - Helpers

    private func date(_ string: String) -> Date {
        dateFormatter.date(from: string)!
    }

    // MARK: - detectCurrentTournament

    func test_detectCurrentTournament_dateWithinRange_returnsActiveTournament() {
        let tournament = makeTournament(
            id: 1,
            name: "The Masters",
            start: "2026-04-09T00:00:00",
            end: "2026-04-12T00:00:00"
        )
        let testDate = date("2026-04-10T12:00:00")

        let result = sut.detectCurrentTournament(from: [tournament], on: testDate)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.TournamentID, 1)
        XCTAssertEqual(result?.Name, "The Masters")
    }

    func test_detectCurrentTournament_dateOutsideRange_returnsNil() {
        let tournament = makeTournament(
            id: 1,
            name: "The Masters",
            start: "2026-04-09T00:00:00",
            end: "2026-04-12T00:00:00"
        )
        let testDate = date("2026-05-01T12:00:00")

        let result = sut.detectCurrentTournament(from: [tournament], on: testDate)

        XCTAssertNil(result)
    }

    func test_detectCurrentTournament_noTournaments_returnsNil() {
        let testDate = date("2026-04-10T12:00:00")

        let result = sut.detectCurrentTournament(from: [], on: testDate)

        XCTAssertNil(result)
    }

    func test_detectCurrentTournament_multipleTournaments_returnsCorrectOne() {
        let masters = makeTournament(
            id: 1,
            name: "The Masters",
            start: "2026-04-09T00:00:00",
            end: "2026-04-12T00:00:00"
        )
        let pga = makeTournament(
            id: 2,
            name: "PGA Championship",
            start: "2026-05-14T00:00:00",
            end: "2026-05-17T00:00:00"
        )
        let usOpen = makeTournament(
            id: 3,
            name: "US Open",
            start: "2026-06-18T00:00:00",
            end: "2026-06-21T00:00:00"
        )
        let testDate = date("2026-05-15T10:00:00")

        let result = sut.detectCurrentTournament(from: [masters, pga, usOpen], on: testDate)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.TournamentID, 2)
        XCTAssertEqual(result?.Name, "PGA Championship")
    }

    func test_detectCurrentTournament_dateExactlyOnStartDate_returnsActiveTournament() {
        let tournament = makeTournament(
            id: 1,
            name: "The Masters",
            start: "2026-04-09T00:00:00",
            end: "2026-04-12T00:00:00"
        )
        let testDate = date("2026-04-09T00:00:00")

        let result = sut.detectCurrentTournament(from: [tournament], on: testDate)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.TournamentID, 1)
    }

    func test_detectCurrentTournament_dateExactlyOnEndDate_returnsActiveTournament() {
        let tournament = makeTournament(
            id: 1,
            name: "The Masters",
            start: "2026-04-09T00:00:00",
            end: "2026-04-12T00:00:00"
        )
        let testDate = date("2026-04-12T00:00:00")

        let result = sut.detectCurrentTournament(from: [tournament], on: testDate)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.TournamentID, 1)
    }

    func test_detectCurrentTournament_oneDayAfterEndDate_returnsActiveTournamentDueToBuffer() {
        let tournament = makeTournament(
            id: 1,
            name: "The Masters",
            start: "2026-04-09T00:00:00",
            end: "2026-04-12T00:00:00"
        )
        // 1 day after EndDate — should still be active due to buffer
        let testDate = date("2026-04-13T00:00:00")

        let result = sut.detectCurrentTournament(from: [tournament], on: testDate)

        XCTAssertNotNil(result, "Tournament should still be active within the 1-day buffer after EndDate")
        XCTAssertEqual(result?.TournamentID, 1)
    }

    func test_detectCurrentTournament_twoDaysAfterEndDate_returnsNil() {
        let tournament = makeTournament(
            id: 1,
            name: "The Masters",
            start: "2026-04-09T00:00:00",
            end: "2026-04-12T00:00:00"
        )
        // 2 days after EndDate — beyond the 1-day buffer
        let testDate = date("2026-04-14T00:00:01")

        let result = sut.detectCurrentTournament(from: [tournament], on: testDate)

        XCTAssertNil(result, "Tournament should not be active beyond the 1-day buffer")
    }

    func test_detectCurrentTournament_dateBeforeStart_returnsNil() {
        let tournament = makeTournament(
            id: 1,
            name: "The Masters",
            start: "2026-04-09T00:00:00",
            end: "2026-04-12T00:00:00"
        )
        let testDate = date("2026-04-08T23:59:59")

        let result = sut.detectCurrentTournament(from: [tournament], on: testDate)

        XCTAssertNil(result)
    }

    // MARK: - findNextTournament

    func test_findNextTournament_returnsNextUpcoming() {
        let masters = makeTournament(
            id: 1,
            name: "The Masters",
            start: "2026-04-09T00:00:00",
            end: "2026-04-12T00:00:00"
        )
        let pga = makeTournament(
            id: 2,
            name: "PGA Championship",
            start: "2026-05-14T00:00:00",
            end: "2026-05-17T00:00:00"
        )
        let usOpen = makeTournament(
            id: 3,
            name: "US Open",
            start: "2026-06-18T00:00:00",
            end: "2026-06-21T00:00:00"
        )
        let testDate = date("2026-04-13T00:00:00")

        let result = sut.findNextTournament(from: [masters, pga, usOpen], after: testDate)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.TournamentID, 2)
        XCTAssertEqual(result?.Name, "PGA Championship")
    }

    func test_findNextTournament_noFutureTournaments_returnsNil() {
        let tournament = makeTournament(
            id: 1,
            name: "The Masters",
            start: "2026-04-09T00:00:00",
            end: "2026-04-12T00:00:00"
        )
        let testDate = date("2026-12-31T23:59:59")

        let result = sut.findNextTournament(from: [tournament], after: testDate)

        XCTAssertNil(result)
    }

    func test_findNextTournament_emptyList_returnsNil() {
        let testDate = date("2026-04-10T00:00:00")

        let result = sut.findNextTournament(from: [], after: testDate)

        XCTAssertNil(result)
    }

    func test_findNextTournament_unsortedInput_returnsEarliestFuture() {
        // Provide tournaments out of chronological order
        let usOpen = makeTournament(
            id: 3,
            name: "US Open",
            start: "2026-06-18T00:00:00",
            end: "2026-06-21T00:00:00"
        )
        let pga = makeTournament(
            id: 2,
            name: "PGA Championship",
            start: "2026-05-14T00:00:00",
            end: "2026-05-17T00:00:00"
        )
        let testDate = date("2026-04-13T00:00:00")

        let result = sut.findNextTournament(from: [usOpen, pga], after: testDate)

        XCTAssertNotNil(result)
        XCTAssertEqual(result?.TournamentID, 2, "Should pick the PGA Championship as the nearest future tournament")
    }
}
