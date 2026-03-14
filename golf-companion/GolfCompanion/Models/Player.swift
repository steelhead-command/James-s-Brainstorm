import Foundation

struct Player: Codable, Identifiable {
    let PlayerID: Int
    let FirstName: String?
    let LastName: String?
    let Weight: Int?
    let Swings: String?
    let PgaDebut: Int?
    let Country: String?
    let BirthDate: String?
    let BirthCity: String?
    let BirthState: String?
    let College: String?
    let PhotoUrl: String?

    var id: Int { PlayerID }

    var fullName: String {
        [FirstName, LastName]
            .compactMap { $0 }
            .joined(separator: " ")
    }
}
