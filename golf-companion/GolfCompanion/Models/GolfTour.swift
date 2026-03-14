import Foundation

enum GolfTour: String, CaseIterable, Identifiable, Codable {
    case pga = "pga"
    case lpga = "lpga"
    case liv = "liv"
    case dpWorld = "eur"
    case champions = "champions-tour"
    case kornFerry = "ntw"
    case tgl = "tgl"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .pga: return "PGA Tour"
        case .lpga: return "LPGA"
        case .liv: return "LIV Golf"
        case .dpWorld: return "DP World"
        case .champions: return "Champions Tour"
        case .kornFerry: return "Korn Ferry"
        case .tgl: return "TGL"
        }
    }

    var shortName: String {
        switch self {
        case .pga: return "PGA"
        case .lpga: return "LPGA"
        case .liv: return "LIV"
        case .dpWorld: return "DP World"
        case .champions: return "Champions"
        case .kornFerry: return "Korn Ferry"
        case .tgl: return "TGL"
        }
    }

    /// ESPN API slug used in URL path
    var espnSlug: String { rawValue }
}
