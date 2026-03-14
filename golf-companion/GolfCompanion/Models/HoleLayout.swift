import Foundation

struct HoleLayout: Identifiable {
    let holeNumber: Int
    let par: Int
    let yards: Int?
    let strokeLossZones: [StrokeLossZone]

    var id: Int { holeNumber }
}

struct StrokeLossZone: Identifiable {
    let id: UUID
    let position: ZonePosition
    let severity: Double
    let description: String
}

enum ZonePosition: String, Codable {
    case greensideLeft
    case greensideRight
    case greensideFront
    case greensideBack
    case fairwayLeft
    case fairwayRight
    case bunkerLeft
    case bunkerRight
    case greensideBunkerLeft
    case greensideBunkerRight
    case water
    case teeBox
}
