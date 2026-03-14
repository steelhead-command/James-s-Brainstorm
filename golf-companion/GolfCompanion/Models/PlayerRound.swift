import Foundation

struct PlayerRound: Codable, Identifiable {
    let PlayerRoundID: Int
    let PlayerTournamentID: Int
    let Number: Int
    let Day: String?
    let Par: Int?
    let Score: Int?
    let BogeyFree: Bool?
    let Birdies: Int?
    let Pars: Int?
    let Bogeys: Int?
    let DoubleBogeys: Int?
    let Eagles: Int?
    let DoubleEagles: Int?
    let HoleInOnes: Int?
    let WorseThanDoubleBogey: Int?
    let TripleBogeys: Int?
    let Holes: [PlayerHole]?
    let TeeTime: String?
    let BackNineStart: Bool?

    var id: Int { PlayerRoundID }

    /// The round score relative to par, or nil if either value is missing.
    var toPar: Int? {
        guard let score = Score, let par = Par else { return nil }
        return score - par
    }
}
