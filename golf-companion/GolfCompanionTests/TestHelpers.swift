import Foundation
@testable import GolfCompanion

// MARK: - Mock Network Client

class MockNetworkClient: NetworkClient {
    var mockResponses: [Any] = []
    var mockError: Error?
    var executeCallCount = 0

    private var responseIndex = 0

    override func execute<R: NetworkRequest>(_ request: R) async throws -> R.Response {
        executeCallCount += 1

        if let error = mockError {
            throw error
        }

        // If we have typed mock responses, return the next one
        if !mockResponses.isEmpty && responseIndex < mockResponses.count {
            let response = mockResponses[responseIndex]
            responseIndex += 1
            if let typed = response as? R.Response {
                return typed
            }
        }

        throw NetworkError.noData
    }

    /// Reset the response index for reuse
    func resetResponseIndex() {
        responseIndex = 0
    }
}

// MARK: - Mock Tournament Detection Service

class MockTournamentDetectionService: TournamentDetectionServiceProtocol {
    var mockResult: Tournament?

    func detectCurrentTournament(from tournaments: [Tournament], on date: Date) -> Tournament? {
        mockResult
    }

    func findNextTournament(from tournaments: [Tournament], after date: Date) -> Tournament? {
        nil
    }
}

// MARK: - Tournament Factory

func makeTournament(
    id: Int,
    name: String,
    start: String,
    end: String,
    season: Int = 2026,
    venue: String? = nil,
    par: Int? = 72
) -> Tournament {
    Tournament(
        TournamentID: id,
        Name: name,
        Season: season,
        StartDate: start,
        EndDate: end,
        Venue: venue,
        Location: nil,
        Par: par,
        Yards: nil,
        Purse: nil,
        City: nil,
        State: nil,
        ZipCode: nil,
        Country: nil,
        TimeZone: nil,
        Format: nil
    )
}

// MARK: - PlayerHole Factory

func makePlayerHole(
    playerRoundID: Int = 1,
    number: Int = 1,
    par: Int = 4,
    score: Int,
    toPar: Int
) -> PlayerHole {
    let isHoleInOne = (score == 1)
    let isDoubleEagle = (toPar <= -3) && !isHoleInOne
    let isEagle = (toPar == -2)
    let isBirdie = (toPar == -1)
    let isPar = (toPar == 0)
    let isBogey = (toPar == 1)
    let isDoubleBogey = (toPar == 2)
    let isWorseThanDoubleBogey = (toPar > 2)

    return PlayerHole(
        PlayerRoundID: playerRoundID,
        Number: number,
        Par: par,
        Score: score,
        ToPar: toPar,
        HoleInOne: isHoleInOne,
        DoubleEagle: isDoubleEagle,
        Eagle: isEagle,
        Birdie: isBirdie,
        IsPar: isPar,
        Bogey: isBogey,
        DoubleBogey: isDoubleBogey,
        WorseThanDoubleBogey: isWorseThanDoubleBogey
    )
}

// MARK: - Leaderboard Factory

func makeLeaderboard(tournamentID: Int, tournamentName: String, players: [PlayerTournament] = []) -> Leaderboard {
    let tournament = makeTournament(id: tournamentID, name: tournamentName, start: "2026-04-09T00:00:00", end: "2026-04-12T00:00:00")
    return Leaderboard(Tournament: tournament, Players: players)
}

func makePlayerTournament(
    playerTournamentID: Int = 1,
    playerID: Int = 100,
    tournamentID: Int = 1,
    name: String = "Test Player",
    rank: Int? = 1,
    totalScore: Double? = -5
) -> PlayerTournament {
    PlayerTournament(
        PlayerTournamentID: playerTournamentID,
        PlayerID: playerID,
        TournamentID: tournamentID,
        Name: name,
        Rank: rank,
        Country: "US",
        TotalScore: totalScore,
        TotalStrokes: 283,
        TotalThrough: 72,
        Earnings: 1_800_000,
        FedExPoints: 500,
        DoubleEagles: 0,
        Eagles: 2,
        Birdies: 18,
        Pars: 40,
        Bogeys: 10,
        DoubleBogeys: 2,
        WorseThanDoubleBogey: 0,
        HoleInOnes: 0,
        MadeCut: 1,
        Win: 0,
        TournamentStatus: "Complete",
        IsAlternate: false,
        IsWithdrawn: false,
        MadeCutDidNotFinish: false,
        Rounds: nil,
        TeeTime: nil,
        OddsToWin: nil
    )
}
