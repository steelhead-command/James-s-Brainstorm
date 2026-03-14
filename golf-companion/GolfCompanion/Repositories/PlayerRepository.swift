import Foundation
import os.log

private let logger = Logger(subsystem: "com.jamesbrainstorms.golfcompanion", category: "PlayerRepository")

// MARK: - Protocol

protocol PlayerRepositoryProtocol {
    func fetchPlayers() async throws -> [Player]
    func fetchPlayer(id: Int) async throws -> Player?
}

// MARK: - Implementation

class PlayerRepository: PlayerRepositoryProtocol {
    let networkClient: NetworkClient
    let cache: GolfCache

    private static let playersCacheKey = "allPlayers"
    private static let cacheTTL: TimeInterval = 7 * 24 * 60 * 60 // 1 week

    init(networkClient: NetworkClient, cache: GolfCache) {
        self.networkClient = networkClient
        self.cache = cache
    }

    func fetchPlayers() async throws -> [Player] {
        if let cached: [Player] = await cache.get(forKey: Self.playersCacheKey) {
            logger.debug("Returning cached players")
            return cached
        }

        let request = FetchPlayersRequest()
        let players = try await networkClient.execute(request)

        await cache.set(players, forKey: Self.playersCacheKey, ttl: Self.cacheTTL)
        logger.debug("Fetched and cached \(players.count) players")
        return players
    }

    func fetchPlayer(id: Int) async throws -> Player? {
        let players = try await fetchPlayers()
        return players.first { $0.PlayerID == id }
    }
}
