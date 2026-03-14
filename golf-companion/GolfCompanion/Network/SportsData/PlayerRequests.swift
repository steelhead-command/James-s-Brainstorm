import Foundation

// MARK: - Fetch Players

struct FetchPlayersRequest: NetworkRequest {
    typealias Response = [Player]

    var baseURL: String { SportsDataAPIConfig.baseURL }
    var path: String { "/json/Players" }
    var method: HTTPMethod { .get }
    var queryItems: [URLQueryItem] {
        [URLQueryItem(name: "key", value: SportsDataAPIConfig.apiKey)]
    }
    var headers: [String: String] { [:] }
    var cachePolicy: URLRequest.CachePolicy { .returnCacheDataElseLoad }
}
