import Foundation

// MARK: - ESPN API Config

enum ESPNAPIConfig {
    static let baseURL = "https://site.api.espn.com"
    static let sportPath = "/apis/site/v2/sports/golf"
}

// MARK: - Fetch Tournament Schedule

struct ESPNFetchScoreboardRequest: NetworkRequest {
    typealias Response = ESPNScoreboard

    let tour: GolfTour
    let season: Int?

    var baseURL: String { ESPNAPIConfig.baseURL }

    var path: String { "\(ESPNAPIConfig.sportPath)/\(tour.espnSlug)/scoreboard" }

    var method: HTTPMethod { .get }

    var queryItems: [URLQueryItem] {
        var items: [URLQueryItem] = []
        if let season {
            items.append(URLQueryItem(name: "dates", value: "\(season)"))
        }
        return items
    }

    var headers: [String: String] { [:] }

    var cachePolicy: URLRequest.CachePolicy { .returnCacheDataElseLoad }
}

// MARK: - Fetch Single Event Detail

struct ESPNFetchEventRequest: NetworkRequest {
    typealias Response = ESPNScoreboard

    let tour: GolfTour
    let eventId: String

    var baseURL: String { ESPNAPIConfig.baseURL }

    var path: String { "\(ESPNAPIConfig.sportPath)/\(tour.espnSlug)/scoreboard" }

    var method: HTTPMethod { .get }

    var queryItems: [URLQueryItem] {
        [URLQueryItem(name: "event", value: eventId)]
    }

    var headers: [String: String] { [:] }

    var cachePolicy: URLRequest.CachePolicy { .reloadIgnoringLocalCacheData }
}
