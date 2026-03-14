import Foundation

// MARK: - Fetch Current Season

struct FetchCurrentSeasonRequest: NetworkRequest {
    typealias Response = Int

    var baseURL: String { SportsDataAPIConfig.baseURL }
    var path: String { "/json/CurrentSeason" }
    var method: HTTPMethod { .get }
    var queryItems: [URLQueryItem] {
        [URLQueryItem(name: "key", value: SportsDataAPIConfig.apiKey)]
    }
    var headers: [String: String] { [:] }
    var cachePolicy: URLRequest.CachePolicy { .returnCacheDataElseLoad }
}

// MARK: - Fetch Tournaments

struct FetchTournamentsRequest: NetworkRequest {
    typealias Response = [Tournament]

    let season: Int

    var baseURL: String { SportsDataAPIConfig.baseURL }
    var path: String { "/json/Tournaments/\(season)" }
    var method: HTTPMethod { .get }
    var queryItems: [URLQueryItem] {
        [URLQueryItem(name: "key", value: SportsDataAPIConfig.apiKey)]
    }
    var headers: [String: String] { [:] }
    var cachePolicy: URLRequest.CachePolicy { .returnCacheDataElseLoad }
}
