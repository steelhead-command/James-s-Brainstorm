import Foundation

enum SportsDataAPIConfig {
    static let baseURL = "https://api.sportsdata.io"
    static var apiKey: String { APISecrets.sportsDataAPIKey }
}
