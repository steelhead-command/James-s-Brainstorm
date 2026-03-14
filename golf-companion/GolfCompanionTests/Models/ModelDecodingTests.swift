import XCTest
@testable import GolfCompanion

// MARK: - Fixture JSON

private enum Fixtures {

    // MARK: Tournament

    static let tournamentFullJSON = """
    {
      "TournamentID": 401,
      "Name": "The Masters",
      "Season": 2026,
      "StartDate": "2026-04-09T00:00:00",
      "EndDate": "2026-04-12T00:00:00",
      "Venue": "Augusta National Golf Club",
      "Location": "Augusta, GA",
      "Par": 72,
      "Yards": 7475,
      "Purse": 18000000,
      "City": "Augusta",
      "State": "GA",
      "Country": "US",
      "TimeZone": "Eastern",
      "Format": "Stroke"
    }
    """.data(using: .utf8)!

    static let tournamentMinimalJSON = """
    {
      "TournamentID": 402,
      "Name": "US Open",
      "Season": 2026
    }
    """.data(using: .utf8)!

    // MARK: Player

    static let playerFullJSON = """
    {
      "PlayerID": 40000088,
      "FirstName": "Tiger",
      "LastName": "Woods",
      "Weight": 185,
      "Swings": "Right",
      "PgaDebut": 1996,
      "Country": "US",
      "BirthDate": "1975-12-30T00:00:00",
      "BirthCity": "Cypress",
      "BirthState": "CA",
      "College": "Stanford",
      "PhotoUrl": "https://example.com/tiger.jpg"
    }
    """.data(using: .utf8)!

    static let playerMinimalJSON = """
    {
      "PlayerID": 40000099
    }
    """.data(using: .utf8)!

    // MARK: PlayerHole

    static func playerHoleJSON(
        score: Int,
        par: Int,
        toPar: Int,
        holeInOne: Bool = false,
        doubleEagle: Bool = false,
        eagle: Bool = false,
        birdie: Bool = false,
        isPar: Bool = false,
        bogey: Bool = false,
        doubleBogey: Bool = false,
        worseThanDoubleBogey: Bool = false,
        number: Int = 1,
        playerRoundID: Int = 100001
    ) -> Data {
        """
        {
          "PlayerRoundID": \(playerRoundID),
          "Number": \(number),
          "Par": \(par),
          "Score": \(score),
          "ToPar": \(toPar),
          "HoleInOne": \(holeInOne),
          "DoubleEagle": \(doubleEagle),
          "Eagle": \(eagle),
          "Birdie": \(birdie),
          "IsPar": \(isPar),
          "Bogey": \(bogey),
          "DoubleBogey": \(doubleBogey),
          "WorseThanDoubleBogey": \(worseThanDoubleBogey)
        }
        """.data(using: .utf8)!
    }

    // MARK: PlayerTournament

    static let playerTournamentFullJSON = """
    {
      "PlayerTournamentID": 50001,
      "PlayerID": 40000088,
      "TournamentID": 401,
      "Name": "Scottie Scheffler",
      "Rank": 1,
      "Country": "US",
      "TotalScore": -12,
      "TotalStrokes": 276,
      "TotalThrough": null,
      "Earnings": 3600000,
      "FedExPoints": 600,
      "Birdies": 20,
      "Pars": 42,
      "Bogeys": 6,
      "DoubleBogeys": 1,
      "Eagles": 2,
      "TournamentStatus": "Complete",
      "IsWithdrawn": false,
      "MadeCut": 1,
      "Rounds": [
        {
          "PlayerRoundID": 100001,
          "PlayerTournamentID": 50001,
          "Number": 1,
          "Day": "2026-04-09T00:00:00",
          "Par": 72,
          "Score": 67,
          "BogeyFree": true,
          "Birdies": 5,
          "Pars": 13,
          "Bogeys": 0,
          "Eagles": 0,
          "Holes": [
            {
              "PlayerRoundID": 100001,
              "Number": 1,
              "Par": 4,
              "Score": 3,
              "ToPar": -1,
              "HoleInOne": false,
              "DoubleEagle": false,
              "Eagle": false,
              "Birdie": true,
              "IsPar": false,
              "Bogey": false,
              "DoubleBogey": false,
              "WorseThanDoubleBogey": false
            }
          ]
        }
      ]
    }
    """.data(using: .utf8)!

    static func playerTournamentJSON(totalScore: Int?) -> Data {
        let scoreValue = totalScore.map { "\($0)" } ?? "null"
        return """
        {
          "PlayerTournamentID": 50002,
          "PlayerID": 40000099,
          "TournamentID": 401,
          "TotalScore": \(scoreValue)
        }
        """.data(using: .utf8)!
    }

    static let playerTournamentNoRoundsJSON = """
    {
      "PlayerTournamentID": 50003,
      "PlayerID": 40000100,
      "TournamentID": 401
    }
    """.data(using: .utf8)!

    // MARK: Leaderboard

    static let leaderboardFullJSON = """
    {
      "Tournament": {
        "TournamentID": 401,
        "Name": "The Masters",
        "Season": 2026,
        "StartDate": "2026-04-09T00:00:00",
        "EndDate": "2026-04-12T00:00:00",
        "Venue": "Augusta National Golf Club",
        "Location": "Augusta, GA",
        "Par": 72,
        "Yards": 7475,
        "Purse": 18000000,
        "City": "Augusta",
        "State": "GA",
        "Country": "US",
        "TimeZone": "Eastern",
        "Format": "Stroke"
      },
      "Players": [
        {
          "PlayerTournamentID": 50001,
          "PlayerID": 40000088,
          "TournamentID": 401,
          "Name": "Scottie Scheffler",
          "Rank": 1,
          "Country": "US",
          "TotalScore": -12,
          "TotalStrokes": 276,
          "TotalThrough": null,
          "Earnings": 3600000,
          "FedExPoints": 600,
          "Birdies": 20,
          "Pars": 42,
          "Bogeys": 6,
          "DoubleBogeys": 1,
          "Eagles": 2,
          "TournamentStatus": "Complete",
          "IsWithdrawn": false,
          "MadeCut": 1,
          "Rounds": [
            {
              "PlayerRoundID": 100001,
              "PlayerTournamentID": 50001,
              "Number": 1,
              "Day": "2026-04-09T00:00:00",
              "Par": 72,
              "Score": 67,
              "BogeyFree": true,
              "Birdies": 5,
              "Pars": 13,
              "Bogeys": 0,
              "Eagles": 0,
              "Holes": [
                {
                  "PlayerRoundID": 100001,
                  "Number": 1,
                  "Par": 4,
                  "Score": 3,
                  "ToPar": -1,
                  "HoleInOne": false,
                  "DoubleEagle": false,
                  "Eagle": false,
                  "Birdie": true,
                  "IsPar": false,
                  "Bogey": false,
                  "DoubleBogey": false,
                  "WorseThanDoubleBogey": false
                },
                {
                  "PlayerRoundID": 100001,
                  "Number": 2,
                  "Par": 5,
                  "Score": 5,
                  "ToPar": 0,
                  "HoleInOne": false,
                  "DoubleEagle": false,
                  "Eagle": false,
                  "Birdie": false,
                  "IsPar": true,
                  "Bogey": false,
                  "DoubleBogey": false,
                  "WorseThanDoubleBogey": false
                }
              ]
            }
          ]
        }
      ]
    }
    """.data(using: .utf8)!
}

// MARK: - Tournament Decoding Tests

final class TournamentDecodingTests: XCTestCase {

    private let decoder = JSONDecoder()

    func testDecodeTournamentWithAllFields() throws {
        let tournament = try decoder.decode(Tournament.self, from: Fixtures.tournamentFullJSON)

        XCTAssertEqual(tournament.TournamentID, 401)
        XCTAssertEqual(tournament.Name, "The Masters")
        XCTAssertEqual(tournament.Season, 2026)
        XCTAssertEqual(tournament.StartDate, "2026-04-09T00:00:00")
        XCTAssertEqual(tournament.EndDate, "2026-04-12T00:00:00")
        XCTAssertEqual(tournament.Venue, "Augusta National Golf Club")
        XCTAssertEqual(tournament.Location, "Augusta, GA")
        XCTAssertEqual(tournament.Par, 72)
        XCTAssertEqual(tournament.Yards, 7475)
        XCTAssertEqual(tournament.Purse, 18_000_000)
        XCTAssertEqual(tournament.City, "Augusta")
        XCTAssertEqual(tournament.State, "GA")
        XCTAssertEqual(tournament.Country, "US")
        XCTAssertEqual(tournament.TimeZone, "Eastern")
        XCTAssertEqual(tournament.Format, "Stroke")
    }

    func testDecodeTournamentWithMinimalFields() throws {
        let tournament = try decoder.decode(Tournament.self, from: Fixtures.tournamentMinimalJSON)

        XCTAssertEqual(tournament.TournamentID, 402)
        XCTAssertEqual(tournament.Name, "US Open")
        XCTAssertEqual(tournament.Season, 2026)
    }

    func testTournamentOptionalFieldsAreNilWhenAbsent() throws {
        let tournament = try decoder.decode(Tournament.self, from: Fixtures.tournamentMinimalJSON)

        XCTAssertNil(tournament.StartDate)
        XCTAssertNil(tournament.EndDate)
        XCTAssertNil(tournament.Venue)
        XCTAssertNil(tournament.Location)
        XCTAssertNil(tournament.Par)
        XCTAssertNil(tournament.Yards)
        XCTAssertNil(tournament.Purse)
        XCTAssertNil(tournament.City)
        XCTAssertNil(tournament.State)
        XCTAssertNil(tournament.Country)
        XCTAssertNil(tournament.TimeZone)
        XCTAssertNil(tournament.Format)
    }

    func testTournamentIdentifiableID() throws {
        let tournament = try decoder.decode(Tournament.self, from: Fixtures.tournamentFullJSON)
        XCTAssertEqual(tournament.id, 401)
    }
}

// MARK: - Player Decoding Tests

final class PlayerDecodingTests: XCTestCase {

    private let decoder = JSONDecoder()

    func testDecodePlayerWithAllFields() throws {
        let player = try decoder.decode(Player.self, from: Fixtures.playerFullJSON)

        XCTAssertEqual(player.PlayerID, 40000088)
        XCTAssertEqual(player.FirstName, "Tiger")
        XCTAssertEqual(player.LastName, "Woods")
        XCTAssertEqual(player.Weight, 185)
        XCTAssertEqual(player.Swings, "Right")
        XCTAssertEqual(player.PgaDebut, 1996)
        XCTAssertEqual(player.Country, "US")
        XCTAssertEqual(player.BirthCity, "Cypress")
        XCTAssertEqual(player.BirthState, "CA")
        XCTAssertEqual(player.College, "Stanford")
        XCTAssertEqual(player.PhotoUrl, "https://example.com/tiger.jpg")
    }

    func testPlayerFullNameComputedProperty() throws {
        let player = try decoder.decode(Player.self, from: Fixtures.playerFullJSON)
        XCTAssertEqual(player.fullName, "Tiger Woods")
    }

    func testPlayerFullNameWithOnlyFirstName() throws {
        let json = """
        {
          "PlayerID": 1,
          "FirstName": "Tiger"
        }
        """.data(using: .utf8)!
        let player = try decoder.decode(Player.self, from: json)
        XCTAssertEqual(player.fullName, "Tiger")
    }

    func testPlayerFullNameWithOnlyLastName() throws {
        let json = """
        {
          "PlayerID": 1,
          "LastName": "Woods"
        }
        """.data(using: .utf8)!
        let player = try decoder.decode(Player.self, from: json)
        XCTAssertEqual(player.fullName, "Woods")
    }

    func testPlayerFullNameWithNoNames() throws {
        let player = try decoder.decode(Player.self, from: Fixtures.playerMinimalJSON)
        XCTAssertEqual(player.fullName, "")
    }

    func testPlayerOptionalFieldsAreNilWhenAbsent() throws {
        let player = try decoder.decode(Player.self, from: Fixtures.playerMinimalJSON)

        XCTAssertNil(player.FirstName)
        XCTAssertNil(player.LastName)
        XCTAssertNil(player.Weight)
        XCTAssertNil(player.Swings)
        XCTAssertNil(player.PgaDebut)
        XCTAssertNil(player.Country)
        XCTAssertNil(player.BirthDate)
        XCTAssertNil(player.BirthCity)
        XCTAssertNil(player.BirthState)
        XCTAssertNil(player.College)
        XCTAssertNil(player.PhotoUrl)
    }

    func testPlayerIdentifiableID() throws {
        let player = try decoder.decode(Player.self, from: Fixtures.playerFullJSON)
        XCTAssertEqual(player.id, 40000088)
    }
}

// MARK: - Leaderboard Decoding Tests

final class LeaderboardDecodingTests: XCTestCase {

    private let decoder = JSONDecoder()

    func testDecodeFullLeaderboard() throws {
        let leaderboard = try decoder.decode(Leaderboard.self, from: Fixtures.leaderboardFullJSON)

        // Tournament
        XCTAssertEqual(leaderboard.Tournament.TournamentID, 401)
        XCTAssertEqual(leaderboard.Tournament.Name, "The Masters")
        XCTAssertEqual(leaderboard.Tournament.Season, 2026)
        XCTAssertEqual(leaderboard.Tournament.Par, 72)

        // Players
        XCTAssertEqual(leaderboard.Players.count, 1)

        let player = leaderboard.Players[0]
        XCTAssertEqual(player.PlayerTournamentID, 50001)
        XCTAssertEqual(player.Name, "Scottie Scheffler")
        XCTAssertEqual(player.Rank, 1)
        XCTAssertEqual(player.TotalScore, -12)
    }

    func testLeaderboardPlayerHasRounds() throws {
        let leaderboard = try decoder.decode(Leaderboard.self, from: Fixtures.leaderboardFullJSON)
        let player = leaderboard.Players[0]

        XCTAssertNotNil(player.Rounds)
        XCTAssertEqual(player.Rounds?.count, 1)

        let round = player.Rounds![0]
        XCTAssertEqual(round.PlayerRoundID, 100001)
        XCTAssertEqual(round.Number, 1)
        XCTAssertEqual(round.Par, 72)
        XCTAssertEqual(round.Score, 67)
        XCTAssertEqual(round.BogeyFree, true)
        XCTAssertEqual(round.Birdies, 5)
    }

    func testLeaderboardRoundHasHoles() throws {
        let leaderboard = try decoder.decode(Leaderboard.self, from: Fixtures.leaderboardFullJSON)
        let round = leaderboard.Players[0].Rounds![0]

        XCTAssertNotNil(round.Holes)
        XCTAssertEqual(round.Holes?.count, 2)

        let hole1 = round.Holes![0]
        XCTAssertEqual(hole1.Number, 1)
        XCTAssertEqual(hole1.Par, 4)
        XCTAssertEqual(hole1.Score, 3)
        XCTAssertEqual(hole1.ToPar, -1)
        XCTAssertTrue(hole1.Birdie)
        XCTAssertFalse(hole1.IsPar)

        let hole2 = round.Holes![1]
        XCTAssertEqual(hole2.Number, 2)
        XCTAssertEqual(hole2.Par, 5)
        XCTAssertEqual(hole2.Score, 5)
        XCTAssertEqual(hole2.ToPar, 0)
        XCTAssertFalse(hole2.Birdie)
        XCTAssertTrue(hole2.IsPar)
    }

    func testLeaderboardFullDecodeChain() throws {
        // Verify the entire Tournament -> Players -> Rounds -> Holes chain decodes without error
        let leaderboard = try decoder.decode(Leaderboard.self, from: Fixtures.leaderboardFullJSON)

        let hole = leaderboard.Players[0].Rounds![0].Holes![0]
        XCTAssertEqual(hole.scoreDescription, "Birdie")
    }
}

// MARK: - PlayerTournament Decoding Tests

final class PlayerTournamentDecodingTests: XCTestCase {

    private let decoder = JSONDecoder()

    func testDecodePlayerTournamentWithAllFields() throws {
        let pt = try decoder.decode(PlayerTournament.self, from: Fixtures.playerTournamentFullJSON)

        XCTAssertEqual(pt.PlayerTournamentID, 50001)
        XCTAssertEqual(pt.PlayerID, 40000088)
        XCTAssertEqual(pt.TournamentID, 401)
        XCTAssertEqual(pt.Name, "Scottie Scheffler")
        XCTAssertEqual(pt.Rank, 1)
        XCTAssertEqual(pt.Country, "US")
        XCTAssertEqual(pt.TotalScore, -12)
        XCTAssertEqual(pt.TotalStrokes, 276)
        XCTAssertNil(pt.TotalThrough)
        XCTAssertEqual(pt.Earnings, 3_600_000)
        XCTAssertEqual(pt.FedExPoints, 600)
        XCTAssertEqual(pt.Birdies, 20)
        XCTAssertEqual(pt.Pars, 42)
        XCTAssertEqual(pt.Bogeys, 6)
        XCTAssertEqual(pt.DoubleBogeys, 1)
        XCTAssertEqual(pt.Eagles, 2)
        XCTAssertEqual(pt.TournamentStatus, "Complete")
        XCTAssertEqual(pt.IsWithdrawn, false)
        XCTAssertEqual(pt.MadeCut, 1)
    }

    func testFormattedScoreNegative() throws {
        let pt = try decoder.decode(PlayerTournament.self, from: Fixtures.playerTournamentJSON(totalScore: -5))
        XCTAssertEqual(pt.formattedScore, "-5")
    }

    func testFormattedScoreEven() throws {
        let pt = try decoder.decode(PlayerTournament.self, from: Fixtures.playerTournamentJSON(totalScore: 0))
        XCTAssertEqual(pt.formattedScore, "E")
    }

    func testFormattedScorePositive() throws {
        let pt = try decoder.decode(PlayerTournament.self, from: Fixtures.playerTournamentJSON(totalScore: 3))
        XCTAssertEqual(pt.formattedScore, "+3")
    }

    func testFormattedScoreNil() throws {
        let pt = try decoder.decode(PlayerTournament.self, from: Fixtures.playerTournamentJSON(totalScore: nil))
        XCTAssertEqual(pt.formattedScore, "--")
    }

    func testPlayerTournamentWithRounds() throws {
        let pt = try decoder.decode(PlayerTournament.self, from: Fixtures.playerTournamentFullJSON)
        XCTAssertNotNil(pt.Rounds)
        XCTAssertEqual(pt.Rounds?.count, 1)
    }

    func testPlayerTournamentWithoutRounds() throws {
        let pt = try decoder.decode(PlayerTournament.self, from: Fixtures.playerTournamentNoRoundsJSON)
        XCTAssertNil(pt.Rounds)
    }

    func testPlayerTournamentIdentifiableID() throws {
        let pt = try decoder.decode(PlayerTournament.self, from: Fixtures.playerTournamentFullJSON)
        XCTAssertEqual(pt.id, 50001)
    }

    func testPlayerTournamentIsActiveInProgress() throws {
        let json = """
        {
          "PlayerTournamentID": 50010,
          "PlayerID": 1,
          "TournamentID": 1,
          "TournamentStatus": "InProgress"
        }
        """.data(using: .utf8)!
        let pt = try decoder.decode(PlayerTournament.self, from: json)
        XCTAssertTrue(pt.isActive)
    }

    func testPlayerTournamentIsActiveComplete() throws {
        let json = """
        {
          "PlayerTournamentID": 50010,
          "PlayerID": 1,
          "TournamentID": 1,
          "TournamentStatus": "Complete"
        }
        """.data(using: .utf8)!
        let pt = try decoder.decode(PlayerTournament.self, from: json)
        XCTAssertFalse(pt.isActive)
    }

    func testPlayerTournamentIsActiveNilStatus() throws {
        let pt = try decoder.decode(PlayerTournament.self, from: Fixtures.playerTournamentNoRoundsJSON)
        XCTAssertFalse(pt.isActive)
    }
}

// MARK: - PlayerRound Decoding Tests

final class PlayerRoundDecodingTests: XCTestCase {

    private let decoder = JSONDecoder()

    func testDecodePlayerRound() throws {
        let json = """
        {
          "PlayerRoundID": 100001,
          "PlayerTournamentID": 50001,
          "Number": 1,
          "Day": "2026-04-09T00:00:00",
          "Par": 72,
          "Score": 67,
          "BogeyFree": true,
          "Birdies": 5,
          "Pars": 13,
          "Bogeys": 0,
          "Eagles": 0
        }
        """.data(using: .utf8)!
        let round = try decoder.decode(PlayerRound.self, from: json)

        XCTAssertEqual(round.PlayerRoundID, 100001)
        XCTAssertEqual(round.PlayerTournamentID, 50001)
        XCTAssertEqual(round.Number, 1)
        XCTAssertEqual(round.Day, "2026-04-09T00:00:00")
        XCTAssertEqual(round.Par, 72)
        XCTAssertEqual(round.Score, 67)
        XCTAssertEqual(round.BogeyFree, true)
        XCTAssertEqual(round.Birdies, 5)
    }

    func testPlayerRoundToParComputed() throws {
        let json = """
        {
          "PlayerRoundID": 100002,
          "PlayerTournamentID": 50001,
          "Number": 2,
          "Par": 72,
          "Score": 68
        }
        """.data(using: .utf8)!
        let round = try decoder.decode(PlayerRound.self, from: json)
        XCTAssertEqual(round.toPar, -4)
    }

    func testPlayerRoundToParNilWhenScoreMissing() throws {
        let json = """
        {
          "PlayerRoundID": 100003,
          "PlayerTournamentID": 50001,
          "Number": 3,
          "Par": 72
        }
        """.data(using: .utf8)!
        let round = try decoder.decode(PlayerRound.self, from: json)
        XCTAssertNil(round.toPar)
    }

    func testPlayerRoundToParNilWhenParMissing() throws {
        let json = """
        {
          "PlayerRoundID": 100004,
          "PlayerTournamentID": 50001,
          "Number": 4,
          "Score": 70
        }
        """.data(using: .utf8)!
        let round = try decoder.decode(PlayerRound.self, from: json)
        XCTAssertNil(round.toPar)
    }

    func testPlayerRoundIdentifiableID() throws {
        let json = """
        {
          "PlayerRoundID": 100005,
          "PlayerTournamentID": 50001,
          "Number": 1
        }
        """.data(using: .utf8)!
        let round = try decoder.decode(PlayerRound.self, from: json)
        XCTAssertEqual(round.id, 100005)
    }
}

// MARK: - PlayerHole Decoding Tests

final class PlayerHoleDecodingTests: XCTestCase {

    private let decoder = JSONDecoder()

    func testDecodePlayerHoleBirdie() throws {
        let hole = try decoder.decode(
            PlayerHole.self,
            from: Fixtures.playerHoleJSON(score: 3, par: 4, toPar: -1, birdie: true)
        )
        XCTAssertEqual(hole.Score, 3)
        XCTAssertEqual(hole.Par, 4)
        XCTAssertEqual(hole.ToPar, -1)
        XCTAssertTrue(hole.Birdie)
        XCTAssertEqual(hole.scoreDescription, "Birdie")
    }

    func testScoreDescriptionEagle() throws {
        let hole = try decoder.decode(
            PlayerHole.self,
            from: Fixtures.playerHoleJSON(score: 3, par: 5, toPar: -2, eagle: true)
        )
        XCTAssertEqual(hole.scoreDescription, "Eagle")
    }

    func testScoreDescriptionDoubleEagle() throws {
        let hole = try decoder.decode(
            PlayerHole.self,
            from: Fixtures.playerHoleJSON(score: 2, par: 5, toPar: -3, doubleEagle: true)
        )
        XCTAssertEqual(hole.scoreDescription, "Double Eagle")
    }

    func testScoreDescriptionHoleInOne() throws {
        let hole = try decoder.decode(
            PlayerHole.self,
            from: Fixtures.playerHoleJSON(score: 1, par: 3, toPar: -2, holeInOne: true)
        )
        XCTAssertEqual(hole.scoreDescription, "Hole-in-One")
    }

    func testScoreDescriptionPar() throws {
        let hole = try decoder.decode(
            PlayerHole.self,
            from: Fixtures.playerHoleJSON(score: 4, par: 4, toPar: 0, isPar: true)
        )
        XCTAssertEqual(hole.scoreDescription, "Par")
    }

    func testScoreDescriptionBogey() throws {
        let hole = try decoder.decode(
            PlayerHole.self,
            from: Fixtures.playerHoleJSON(score: 5, par: 4, toPar: 1, bogey: true)
        )
        XCTAssertEqual(hole.scoreDescription, "Bogey")
    }

    func testScoreDescriptionDoubleBogey() throws {
        let hole = try decoder.decode(
            PlayerHole.self,
            from: Fixtures.playerHoleJSON(score: 6, par: 4, toPar: 2, doubleBogey: true)
        )
        XCTAssertEqual(hole.scoreDescription, "Double Bogey")
    }

    func testScoreDescriptionWorseThanDoubleBogey() throws {
        let hole = try decoder.decode(
            PlayerHole.self,
            from: Fixtures.playerHoleJSON(score: 7, par: 4, toPar: 3, worseThanDoubleBogey: true)
        )
        XCTAssertEqual(hole.scoreDescription, "Worse than Double Bogey")
    }

    func testScoreDescriptionUnknownWhenAllFlagsAreFalse() throws {
        let hole = try decoder.decode(
            PlayerHole.self,
            from: Fixtures.playerHoleJSON(score: 4, par: 4, toPar: 0)
        )
        XCTAssertEqual(hole.scoreDescription, "Unknown")
    }

    func testHoleInOneTakesPrecedenceOverEagle() throws {
        // Both HoleInOne and Eagle set to true; HoleInOne should win
        let hole = try decoder.decode(
            PlayerHole.self,
            from: Fixtures.playerHoleJSON(score: 1, par: 3, toPar: -2, holeInOne: true, eagle: true)
        )
        XCTAssertEqual(hole.scoreDescription, "Hole-in-One")
    }

    func testPlayerHoleIdentifiableID() throws {
        let hole = try decoder.decode(
            PlayerHole.self,
            from: Fixtures.playerHoleJSON(score: 4, par: 4, toPar: 0, isPar: true, number: 7, playerRoundID: 200)
        )
        XCTAssertEqual(hole.id, "200-7")
    }
}

// MARK: - HoleHistoricalStats Tests

final class HoleHistoricalStatsTests: XCTestCase {

    func testAverageToParAbovePar() {
        let stats = HoleHistoricalStats(
            holeNumber: 12,
            par: 3,
            averageScore: 3.28,
            birdiePercentage: 8.0,
            parPercentage: 60.0,
            bogeyPercentage: 25.0,
            doubleBogeyOrWorsePercentage: 5.0,
            eaglePercentage: 2.0,
            scoreLikelihood: ScoreLikelihood(
                eagle: 0.02, birdie: 0.08, par: 0.60, bogey: 0.25, doubleBogeyOrWorse: 0.05
            ),
            sampleSize: 500
        )

        XCTAssertEqual(stats.averageToPar, 0.28, accuracy: 0.001)
    }

    func testAverageToParBelowPar() {
        let stats = HoleHistoricalStats(
            holeNumber: 15,
            par: 5,
            averageScore: 4.72,
            birdiePercentage: 30.0,
            parPercentage: 50.0,
            bogeyPercentage: 12.0,
            doubleBogeyOrWorsePercentage: 3.0,
            eaglePercentage: 5.0,
            scoreLikelihood: ScoreLikelihood(
                eagle: 0.05, birdie: 0.30, par: 0.50, bogey: 0.12, doubleBogeyOrWorse: 0.03
            ),
            sampleSize: 500
        )

        XCTAssertEqual(stats.averageToPar, -0.28, accuracy: 0.001)
    }

    func testAverageToParExactlyPar() {
        let stats = HoleHistoricalStats(
            holeNumber: 1,
            par: 4,
            averageScore: 4.0,
            birdiePercentage: 15.0,
            parPercentage: 70.0,
            bogeyPercentage: 15.0,
            doubleBogeyOrWorsePercentage: 0.0,
            eaglePercentage: 0.0,
            scoreLikelihood: ScoreLikelihood(
                eagle: 0.0, birdie: 0.15, par: 0.70, bogey: 0.15, doubleBogeyOrWorse: 0.0
            ),
            sampleSize: 300
        )

        XCTAssertEqual(stats.averageToPar, 0.0, accuracy: 0.001)
    }

    func testIdentifiableID() {
        let stats = HoleHistoricalStats(
            holeNumber: 18,
            par: 4,
            averageScore: 4.1,
            birdiePercentage: 10.0,
            parPercentage: 65.0,
            bogeyPercentage: 20.0,
            doubleBogeyOrWorsePercentage: 4.0,
            eaglePercentage: 1.0,
            scoreLikelihood: ScoreLikelihood(
                eagle: 0.01, birdie: 0.10, par: 0.65, bogey: 0.20, doubleBogeyOrWorse: 0.04
            ),
            sampleSize: 400
        )

        XCTAssertEqual(stats.id, 18)
    }
}

// MARK: - ScoreLikelihood Tests

final class ScoreLikelihoodModelTests: XCTestCase {

    func testProbabilitiesStoredCorrectly() {
        let likelihood = ScoreLikelihood(
            eagle: 0.02,
            birdie: 0.15,
            par: 0.55,
            bogey: 0.22,
            doubleBogeyOrWorse: 0.06
        )

        XCTAssertEqual(likelihood.eagle, 0.02, accuracy: 0.0001)
        XCTAssertEqual(likelihood.birdie, 0.15, accuracy: 0.0001)
        XCTAssertEqual(likelihood.par, 0.55, accuracy: 0.0001)
        XCTAssertEqual(likelihood.bogey, 0.22, accuracy: 0.0001)
        XCTAssertEqual(likelihood.doubleBogeyOrWorse, 0.06, accuracy: 0.0001)
    }

    func testDisplayItemsCount() {
        let likelihood = ScoreLikelihood(
            eagle: 0.01, birdie: 0.10, par: 0.60, bogey: 0.20, doubleBogeyOrWorse: 0.09
        )

        XCTAssertEqual(likelihood.displayItems.count, 5)
    }

    func testDisplayItemsLabelsAndOrder() {
        let likelihood = ScoreLikelihood(
            eagle: 0.01, birdie: 0.10, par: 0.60, bogey: 0.20, doubleBogeyOrWorse: 0.09
        )

        let labels = likelihood.displayItems.map(\.label)
        XCTAssertEqual(labels, ["Eagle", "Birdie", "Par", "Bogey", "Double Bogey+"])
    }

    func testDisplayItemsProbabilitiesMatchInput() {
        let likelihood = ScoreLikelihood(
            eagle: 0.03, birdie: 0.18, par: 0.50, bogey: 0.24, doubleBogeyOrWorse: 0.05
        )

        let probs = likelihood.displayItems.map(\.probability)
        XCTAssertEqual(probs[0], 0.03, accuracy: 0.0001)
        XCTAssertEqual(probs[1], 0.18, accuracy: 0.0001)
        XCTAssertEqual(probs[2], 0.50, accuracy: 0.0001)
        XCTAssertEqual(probs[3], 0.24, accuracy: 0.0001)
        XCTAssertEqual(probs[4], 0.05, accuracy: 0.0001)
    }

    func testZeroProbabilities() {
        let likelihood = ScoreLikelihood(
            eagle: 0.0, birdie: 0.0, par: 1.0, bogey: 0.0, doubleBogeyOrWorse: 0.0
        )

        XCTAssertEqual(likelihood.eagle, 0.0)
        XCTAssertEqual(likelihood.par, 1.0)
    }
}
