import Foundation

// MARK: - Fetch Leaderboard

struct FetchLeaderboardRequest: NetworkRequest {
    typealias Response = Leaderboard

    let tournamentId: Int

    var baseURL: String { SportsDataAPIConfig.baseURL }
    var path: String { "/json/Leaderboard/\(tournamentId)" }
    var method: HTTPMethod { .get }
    var queryItems: [URLQueryItem] {
        [URLQueryItem(name: "key", value: SportsDataAPIConfig.apiKey)]
    }
    var headers: [String: String] { [:] }
    var cachePolicy: URLRequest.CachePolicy { .reloadIgnoringLocalCacheData }
}
