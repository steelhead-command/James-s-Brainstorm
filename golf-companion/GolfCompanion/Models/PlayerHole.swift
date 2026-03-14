import Foundation

struct PlayerHole: Codable, Identifiable {
    let PlayerRoundID: Int
    let Number: Int
    let Par: Int
    let Score: Int
    let ToPar: Int
    let HoleInOne: Bool
    let DoubleEagle: Bool
    let Eagle: Bool
    let Birdie: Bool
    let IsPar: Bool
    let Bogey: Bool
    let DoubleBogey: Bool
    let WorseThanDoubleBogey: Bool

    var id: String { "\(PlayerRoundID)-\(Number)" }

    /// A human-readable description of the score on this hole.
    var scoreDescription: String {
        if HoleInOne { return "Hole-in-One" }
        if DoubleEagle { return "Double Eagle" }
        if Eagle { return "Eagle" }
        if Birdie { return "Birdie" }
        if IsPar { return "Par" }
        if Bogey { return "Bogey" }
        if DoubleBogey { return "Double Bogey" }
        if WorseThanDoubleBogey { return "Worse than Double Bogey" }
        return "Unknown"
    }
}
