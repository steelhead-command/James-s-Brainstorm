import Foundation

struct PlayerTournament: Codable, Identifiable {
    let PlayerTournamentID: Int
    let PlayerID: Int
    let TournamentID: Int
    let Name: String?
    let Rank: Int?
    let Country: String?
    let TotalScore: Double?
    let TotalStrokes: Double?
    let TotalThrough: Int?
    let Earnings: Double?
    let FedExPoints: Int?
    let DoubleEagles: Double?
    let Eagles: Double?
    let Birdies: Double?
    let Pars: Double?
    let Bogeys: Double?
    let DoubleBogeys: Double?
    let WorseThanDoubleBogey: Double?
    let HoleInOnes: Double?
    let MadeCut: Double?
    let Win: Double?
    let TournamentStatus: String?
    let IsAlternate: Bool?
    let IsWithdrawn: Bool?
    let MadeCutDidNotFinish: Bool?
    let Rounds: [PlayerRound]?
    let TeeTime: String?
    let OddsToWin: Double?

    var id: Int { PlayerTournamentID }

    // MARK: - Computed Properties

    /// Formats the score relative to par (e.g., "-5", "E", "+3").
    var formattedScore: String {
        guard let score = TotalScore else { return "--" }
        let intScore = Int(score)
        if intScore == 0 {
            return "E"
        } else if intScore > 0 {
            return "+\(intScore)"
        } else {
            return "\(intScore)"
        }
    }

    /// Whether the player is currently active in the tournament.
    var isActive: Bool {
        guard let status = TournamentStatus else { return false }
        return status == "InProgress" || status == "Active"
    }
}
