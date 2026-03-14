import XCTest
@testable import GolfCompanion

@MainActor
final class HoleByHoleViewModelTests: XCTestCase {

    private var sut: HoleByHoleViewModel!

    override func setUp() {
        super.setUp()

        let player = makePlayerTournament(playerTournamentID: 1, playerID: 100, name: "Test Player")

        // Create a historical leaderboard with round data
        let holes: [PlayerHole] = (1...18).map { number in
            makePlayerHole(number: number, par: 4, score: 4, toPar: 0)
        }
        let round = PlayerRound(
            PlayerRoundID: 1,
            PlayerTournamentID: 1,
            Number: 1,
            Day: nil,
            Par: 72,
            Score: 72,
            BogeyFree: true,
            Birdies: 0,
            Pars: 18,
            Bogeys: 0,
            DoubleBogeys: 0,
            Eagles: 0,
            DoubleEagles: 0,
            HoleInOnes: 0,
            WorseThanDoubleBogey: 0,
            TripleBogeys: 0,
            Holes: holes,
            TeeTime: nil,
            BackNineStart: false
        )
        let playerWithRounds = PlayerTournament(
            PlayerTournamentID: 1,
            PlayerID: 100,
            TournamentID: 1,
            Name: "Test Player",
            Rank: 1,
            Country: "US",
            TotalScore: 0,
            TotalStrokes: 72,
            TotalThrough: 18,
            Earnings: nil,
            FedExPoints: nil,
            DoubleEagles: 0,
            Eagles: 0,
            Birdies: 0,
            Pars: 18,
            Bogeys: 0,
            DoubleBogeys: 0,
            WorseThanDoubleBogey: 0,
            HoleInOnes: 0,
            MadeCut: 1,
            Win: 0,
            TournamentStatus: "Complete",
            IsAlternate: false,
            IsWithdrawn: false,
            MadeCutDidNotFinish: false,
            Rounds: [round],
            TeeTime: nil,
            OddsToWin: nil
        )

        let tournament = makeTournament(id: 1, name: "Masters", start: "2026-04-09T00:00:00", end: "2026-04-12T00:00:00")
        let leaderboard = Leaderboard(Tournament: tournament, Players: [playerWithRounds])

        sut = HoleByHoleViewModel(
            player: player,
            historicalLeaderboards: [leaderboard],
            historicalStatsService: HistoricalStatsService(
                calculator: ScoreLikelihoodCalculator(),
                strokeLossAnalyzer: StrokeLossAnalyzer()
            ),
            strokeLossAnalyzer: StrokeLossAnalyzer()
        )
    }

    override func tearDown() {
        sut = nil
        super.tearDown()
    }

    func test_computeStats_generates18Holes() {
        sut.computeStats()

        XCTAssertEqual(sut.holeStats.count, 18)
        XCTAssertEqual(sut.holeLayouts.count, 18)
    }

    func test_computeStats_holeStatsHaveCorrectNumbers() {
        sut.computeStats()

        for i in 0..<18 {
            XCTAssertEqual(sut.holeStats[i].holeNumber, i + 1)
        }
    }

    func test_computeStats_allParHolesProduceNoStrokeLossZones() {
        sut.computeStats()

        // All holes are par with 0% bogey rate, so no zones
        for layout in sut.holeLayouts {
            XCTAssertTrue(layout.strokeLossZones.isEmpty,
                          "Hole \(layout.holeNumber) should have no stroke loss zones for all-par data")
        }
    }

    func test_computeStats_setsIsLoadingToFalse() {
        sut.computeStats()

        XCTAssertFalse(sut.isLoading)
    }
}
