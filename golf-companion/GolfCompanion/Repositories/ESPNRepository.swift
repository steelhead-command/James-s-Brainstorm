import Foundation
import os.log

private let logger = Logger(subsystem: "com.jamesbrainstorms.golfcompanion", category: "ESPNRepository")

// MARK: - Protocol

protocol ESPNRepositoryProtocol {
    func fetchTournaments(tour: GolfTour) async throws -> [ESPNEvent]
    func fetchLeaderboard(tour: GolfTour, eventId: String) async throws -> Leaderboard
}

// MARK: - Implementation

class ESPNRepository: ESPNRepositoryProtocol {
    let networkClient: NetworkClient
    let cache: GolfCache

    private static let tournamentsCacheKeyPrefix = "espn_tournaments_"
    private static let tournamentsCacheTTL: TimeInterval = 30 * 60 // 30 minutes

    init(networkClient: NetworkClient, cache: GolfCache) {
        self.networkClient = networkClient
        self.cache = cache
    }

    func fetchTournaments(tour: GolfTour) async throws -> [ESPNEvent] {
        let cacheKey = "\(Self.tournamentsCacheKeyPrefix)\(tour.rawValue)"

        if let cached: [ESPNEvent] = await cache.get(forKey: cacheKey) {
            logger.debug("Returning cached ESPN tournaments for \(tour.displayName)")
            return cached
        }

        let year = Calendar.current.component(.year, from: Date())
        let request = ESPNFetchScoreboardRequest(tour: tour, season: year)
        let scoreboard = try await networkClient.execute(request)

        await cache.set(scoreboard.events, forKey: cacheKey, ttl: Self.tournamentsCacheTTL)
        logger.debug("Fetched \(scoreboard.events.count) ESPN events for \(tour.displayName)")
        return scoreboard.events
    }

    func fetchLeaderboard(tour: GolfTour, eventId: String) async throws -> Leaderboard {
        logger.debug("Fetching ESPN leaderboard for event \(eventId) on \(tour.displayName)")

        let request = ESPNFetchEventRequest(tour: tour, eventId: eventId)
        let scoreboard = try await networkClient.execute(request)

        guard let event = scoreboard.events.first else {
            throw NetworkError.noData
        }

        let tournament = event.toDomainTournament(tour: tour)
        let tournamentID = Int(event.id) ?? event.id.hashValue

        let players = (event.competitions?.first?.competitors ?? []).map { competitor in
            competitor.toDomainPlayer(tournamentID: tournamentID)
        }

        return Leaderboard(Tournament: tournament, Players: players)
    }
}
