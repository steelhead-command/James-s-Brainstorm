import XCTest
@testable import GolfCompanion

final class StrokeLossAnalyzerTests: XCTestCase {

    private var sut: StrokeLossAnalyzer!

    override func setUp() {
        super.setUp()
        sut = StrokeLossAnalyzer()
    }

    override func tearDown() {
        sut = nil
        super.tearDown()
    }

    // MARK: - High Bogey Rate on Par 3

    func test_analyzeStrokeLoss_highBogeyRateOnPar3_producesGreensideZones() {
        // 10 holes: 5 bogeys, 2 double bogeys, 3 pars → 70% trouble rate (> 30% threshold)
        let holes: [PlayerHole] = [
            makePlayerHole(number: 1, par: 3, score: 4, toPar: 1),  // bogey
            makePlayerHole(number: 2, par: 3, score: 4, toPar: 1),  // bogey
            makePlayerHole(number: 3, par: 3, score: 4, toPar: 1),  // bogey
            makePlayerHole(number: 4, par: 3, score: 4, toPar: 1),  // bogey
            makePlayerHole(number: 5, par: 3, score: 4, toPar: 1),  // bogey
            makePlayerHole(number: 6, par: 3, score: 5, toPar: 2),  // double bogey
            makePlayerHole(number: 7, par: 3, score: 5, toPar: 2),  // double bogey
            makePlayerHole(number: 8, par: 3, score: 3, toPar: 0),  // par
            makePlayerHole(number: 9, par: 3, score: 3, toPar: 0),  // par
            makePlayerHole(number: 10, par: 3, score: 3, toPar: 0), // par
        ]

        let zones = sut.analyzeStrokeLoss(holes: holes, par: 3)

        XCTAssertFalse(zones.isEmpty, "High trouble rate on par 3 should produce zones")
        XCTAssertEqual(zones.count, 2, "Par 3 should produce 2 greenside zones")

        let positions = zones.map(\.position)
        XCTAssertTrue(positions.contains(.greensideBunkerLeft), "Should include greenside bunker left zone")
        XCTAssertTrue(positions.contains(.greensideBunkerRight), "Should include greenside bunker right zone")
    }

    // MARK: - Low Bogey Rate

    func test_analyzeStrokeLoss_lowBogeyRate_producesNoZones() {
        // 10 holes: 1 bogey, 9 pars → 10% trouble rate (< 30% threshold)
        let holes: [PlayerHole] = [
            makePlayerHole(number: 1, par: 4, score: 5, toPar: 1),  // bogey
            makePlayerHole(number: 2, par: 4, score: 4, toPar: 0),  // par
            makePlayerHole(number: 3, par: 4, score: 4, toPar: 0),  // par
            makePlayerHole(number: 4, par: 4, score: 4, toPar: 0),  // par
            makePlayerHole(number: 5, par: 4, score: 4, toPar: 0),  // par
            makePlayerHole(number: 6, par: 4, score: 4, toPar: 0),  // par
            makePlayerHole(number: 7, par: 4, score: 4, toPar: 0),  // par
            makePlayerHole(number: 8, par: 4, score: 4, toPar: 0),  // par
            makePlayerHole(number: 9, par: 4, score: 4, toPar: 0),  // par
            makePlayerHole(number: 10, par: 4, score: 4, toPar: 0), // par
        ]

        let zones = sut.analyzeStrokeLoss(holes: holes, par: 4)

        XCTAssertTrue(zones.isEmpty, "Low trouble rate should produce no zones")
    }

    // MARK: - Mixed Scores on Par 5

    func test_analyzeStrokeLoss_mixedScoresOnPar5_producesAppropriateZones() {
        // 10 holes: 4 bogeys, 1 double bogey, 5 pars → 50% trouble rate
        let holes: [PlayerHole] = [
            makePlayerHole(number: 1, par: 5, score: 6, toPar: 1),  // bogey
            makePlayerHole(number: 2, par: 5, score: 6, toPar: 1),  // bogey
            makePlayerHole(number: 3, par: 5, score: 6, toPar: 1),  // bogey
            makePlayerHole(number: 4, par: 5, score: 6, toPar: 1),  // bogey
            makePlayerHole(number: 5, par: 5, score: 7, toPar: 2),  // double bogey
            makePlayerHole(number: 6, par: 5, score: 5, toPar: 0),  // par
            makePlayerHole(number: 7, par: 5, score: 5, toPar: 0),  // par
            makePlayerHole(number: 8, par: 5, score: 5, toPar: 0),  // par
            makePlayerHole(number: 9, par: 5, score: 5, toPar: 0),  // par
            makePlayerHole(number: 10, par: 5, score: 5, toPar: 0), // par
        ]

        let zones = sut.analyzeStrokeLoss(holes: holes, par: 5)

        XCTAssertFalse(zones.isEmpty, "50% trouble rate on par 5 should produce zones")
        XCTAssertEqual(zones.count, 4, "Par 5 should produce 4 zones (fairway left/right, greenside left/right)")

        let positions = zones.map(\.position)
        XCTAssertTrue(positions.contains(.fairwayLeft))
        XCTAssertTrue(positions.contains(.fairwayRight))
        XCTAssertTrue(positions.contains(.greensideLeft))
        XCTAssertTrue(positions.contains(.greensideRight))
    }

    // MARK: - Empty Input

    func test_analyzeStrokeLoss_emptyHoles_returnsNoZones() {
        let zones = sut.analyzeStrokeLoss(holes: [], par: 4)

        XCTAssertTrue(zones.isEmpty)
    }

    // MARK: - Severity Calculation

    func test_calculateSeverity_troubleRateBelow1_returnsTroubleRate() {
        let severity = sut.calculateSeverity(troubleRate: 0.6)

        XCTAssertEqual(severity, 0.6, accuracy: 0.001)
    }

    func test_calculateSeverity_troubleRateAtOne_returnsOne() {
        let severity = sut.calculateSeverity(troubleRate: 1.0)

        XCTAssertEqual(severity, 1.0, accuracy: 0.001)
    }

    func test_calculateSeverity_troubleRateAboveOne_clampedToOne() {
        let severity = sut.calculateSeverity(troubleRate: 1.5)

        XCTAssertEqual(severity, 1.0, accuracy: 0.001, "Severity should be clamped to 1.0")
    }

    func test_calculateSeverity_zeroTroubleRate_returnsZero() {
        let severity = sut.calculateSeverity(troubleRate: 0.0)

        XCTAssertEqual(severity, 0.0, accuracy: 0.001)
    }

    // MARK: - Zone Severity Values

    func test_analyzeStrokeLoss_highTroubleRate_zonesSeverityMatchesCalculation() {
        // 10 holes: 7 bogeys, 3 pars → 70% trouble rate
        let holes: [PlayerHole] = (1...7).map { number in
            makePlayerHole(number: number, par: 4, score: 5, toPar: 1)
        } + (8...10).map { number in
            makePlayerHole(number: number, par: 4, score: 4, toPar: 0)
        }

        let zones = sut.analyzeStrokeLoss(holes: holes, par: 4)
        let expectedSeverity = sut.calculateSeverity(troubleRate: 0.7)

        XCTAssertFalse(zones.isEmpty)
        for zone in zones {
            XCTAssertEqual(zone.severity, expectedSeverity, accuracy: 0.001,
                           "Zone severity should match calculated severity")
        }
    }

    // MARK: - Par 4 Zones

    func test_analyzeStrokeLoss_highTroubleRateOnPar4_producesFairwayAndGreensideZones() {
        let holes: [PlayerHole] = (1...5).map { number in
            makePlayerHole(number: number, par: 4, score: 5, toPar: 1) // bogey
        } + [
            makePlayerHole(number: 6, par: 4, score: 4, toPar: 0),  // par
            makePlayerHole(number: 7, par: 4, score: 4, toPar: 0),  // par
            makePlayerHole(number: 8, par: 4, score: 4, toPar: 0),  // par
        ]

        let zones = sut.analyzeStrokeLoss(holes: holes, par: 4)

        // 5/8 = 62.5% trouble rate, above 25% threshold
        XCTAssertEqual(zones.count, 4, "Par 4 should produce 4 zones (fairway left/right, greenside left/right)")

        let positions = zones.map(\.position)
        XCTAssertTrue(positions.contains(.fairwayLeft))
        XCTAssertTrue(positions.contains(.fairwayRight))
        XCTAssertTrue(positions.contains(.greensideLeft))
        XCTAssertTrue(positions.contains(.greensideRight))
    }
}
