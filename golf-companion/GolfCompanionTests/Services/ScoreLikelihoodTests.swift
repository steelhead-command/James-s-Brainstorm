import XCTest
@testable import GolfCompanion

final class ScoreLikelihoodTests: XCTestCase {

    private var sut: ScoreLikelihoodCalculator!

    override func setUp() {
        super.setUp()
        sut = ScoreLikelihoodCalculator()
    }

    override func tearDown() {
        sut = nil
        super.tearDown()
    }

    // MARK: - Mixed Scores

    func test_calculate_mixedScoresOnPar4_returnsCorrectPercentages() {
        // 10 holes on par 4: 3 birdies, 5 pars, 1 bogey, 1 eagle
        let holes: [PlayerHole] = [
            makePlayerHole(number: 1, par: 4, score: 3, toPar: -1),  // birdie
            makePlayerHole(number: 2, par: 4, score: 3, toPar: -1),  // birdie
            makePlayerHole(number: 3, par: 4, score: 3, toPar: -1),  // birdie
            makePlayerHole(number: 4, par: 4, score: 4, toPar: 0),   // par
            makePlayerHole(number: 5, par: 4, score: 4, toPar: 0),   // par
            makePlayerHole(number: 6, par: 4, score: 4, toPar: 0),   // par
            makePlayerHole(number: 7, par: 4, score: 4, toPar: 0),   // par
            makePlayerHole(number: 8, par: 4, score: 4, toPar: 0),   // par
            makePlayerHole(number: 9, par: 4, score: 5, toPar: 1),   // bogey
            makePlayerHole(number: 10, par: 4, score: 2, toPar: -2), // eagle
        ]

        let result = sut.calculate(from: holes)

        XCTAssertEqual(result.eagle, 0.1, accuracy: 0.001, "1 eagle out of 10 = 10%")
        XCTAssertEqual(result.birdie, 0.3, accuracy: 0.001, "3 birdies out of 10 = 30%")
        XCTAssertEqual(result.par, 0.5, accuracy: 0.001, "5 pars out of 10 = 50%")
        XCTAssertEqual(result.bogey, 0.1, accuracy: 0.001, "1 bogey out of 10 = 10%")
        XCTAssertEqual(result.doubleBogeyOrWorse, 0.0, accuracy: 0.001, "0 double bogeys = 0%")
    }

    // MARK: - All Pars

    func test_calculate_allPars_returns100PercentPar() {
        let holes: [PlayerHole] = (1...5).map { number in
            makePlayerHole(number: number, par: 4, score: 4, toPar: 0)
        }

        let result = sut.calculate(from: holes)

        XCTAssertEqual(result.eagle, 0.0, accuracy: 0.001)
        XCTAssertEqual(result.birdie, 0.0, accuracy: 0.001)
        XCTAssertEqual(result.par, 1.0, accuracy: 0.001, "All pars should yield 100%")
        XCTAssertEqual(result.bogey, 0.0, accuracy: 0.001)
        XCTAssertEqual(result.doubleBogeyOrWorse, 0.0, accuracy: 0.001)
    }

    // MARK: - Empty Array

    func test_calculate_emptyArray_returnsAllZeros() {
        let result = sut.calculate(from: [])

        XCTAssertEqual(result.eagle, 0.0)
        XCTAssertEqual(result.birdie, 0.0)
        XCTAssertEqual(result.par, 0.0)
        XCTAssertEqual(result.bogey, 0.0)
        XCTAssertEqual(result.doubleBogeyOrWorse, 0.0)
    }

    // MARK: - Single Hole

    func test_calculate_singleBirdie_returns100PercentBirdie() {
        let holes = [makePlayerHole(number: 1, par: 4, score: 3, toPar: -1)]

        let result = sut.calculate(from: holes)

        XCTAssertEqual(result.birdie, 1.0, accuracy: 0.001, "Single birdie should be 100%")
        XCTAssertEqual(result.eagle, 0.0, accuracy: 0.001)
        XCTAssertEqual(result.par, 0.0, accuracy: 0.001)
        XCTAssertEqual(result.bogey, 0.0, accuracy: 0.001)
        XCTAssertEqual(result.doubleBogeyOrWorse, 0.0, accuracy: 0.001)
    }

    func test_calculate_singleEagle_returns100PercentEagle() {
        let holes = [makePlayerHole(number: 1, par: 4, score: 2, toPar: -2)]

        let result = sut.calculate(from: holes)

        XCTAssertEqual(result.eagle, 1.0, accuracy: 0.001, "Single eagle should be 100%")
        XCTAssertEqual(result.birdie, 0.0, accuracy: 0.001)
        XCTAssertEqual(result.par, 0.0, accuracy: 0.001)
    }

    func test_calculate_singleDoubleBogey_returns100PercentDoubleBogeyOrWorse() {
        let holes = [makePlayerHole(number: 1, par: 4, score: 6, toPar: 2)]

        let result = sut.calculate(from: holes)

        XCTAssertEqual(result.doubleBogeyOrWorse, 1.0, accuracy: 0.001)
        XCTAssertEqual(result.bogey, 0.0, accuracy: 0.001)
        XCTAssertEqual(result.par, 0.0, accuracy: 0.001)
    }

    // MARK: - Worse Than Double Bogey

    func test_calculate_worseThanDoubleBogey_countsInDoubleBogeyOrWorse() {
        let holes = [makePlayerHole(number: 1, par: 4, score: 7, toPar: 3)]

        let result = sut.calculate(from: holes)

        XCTAssertEqual(result.doubleBogeyOrWorse, 1.0, accuracy: 0.001, "Triple bogey+ should count in doubleBogeyOrWorse")
    }

    // MARK: - Double Eagle

    func test_calculate_doubleEagle_countsInEagle() {
        // Double eagle: toPar <= -3 and not a hole-in-one
        let holes = [makePlayerHole(number: 1, par: 5, score: 2, toPar: -3)]

        let result = sut.calculate(from: holes)

        XCTAssertEqual(result.eagle, 1.0, accuracy: 0.001, "Double eagle (albatross) should count in eagle bucket")
    }

    // MARK: - Probabilities Sum to 1

    func test_calculate_mixedScores_probabilitiesSumToOne() {
        let holes: [PlayerHole] = [
            makePlayerHole(number: 1, par: 4, score: 2, toPar: -2),  // eagle
            makePlayerHole(number: 2, par: 4, score: 3, toPar: -1),  // birdie
            makePlayerHole(number: 3, par: 4, score: 4, toPar: 0),   // par
            makePlayerHole(number: 4, par: 4, score: 5, toPar: 1),   // bogey
            makePlayerHole(number: 5, par: 4, score: 6, toPar: 2),   // double bogey
        ]

        let result = sut.calculate(from: holes)
        let sum = result.eagle + result.birdie + result.par + result.bogey + result.doubleBogeyOrWorse

        XCTAssertEqual(sum, 1.0, accuracy: 0.001, "All probabilities should sum to 1.0")
    }
}
