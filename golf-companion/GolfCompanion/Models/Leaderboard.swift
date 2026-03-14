import Foundation

struct Leaderboard: Codable {
    let Tournament: Tournament
    let Players: [PlayerTournament]
}
