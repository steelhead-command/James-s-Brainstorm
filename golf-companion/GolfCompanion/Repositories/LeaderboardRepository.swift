import Foundation
import os.log

private let logger = Logger(subsystem: "com.jamesbrainstorms.golfcompanion", category: "LeaderboardRepository")

// MARK: - Protocol

protocol LeaderboardRepositoryProtocol {
    func fetchLeaderboard(tournamentId: Int) async throws -> Leaderboard
    func fetchHistoricalLeaderboards(tournamentIds: [Int]) async throws -> [Leaderboard]
}

// MARK: - Implementation

class LeaderboardRepository: LeaderboardRepositoryProtocol {
    let networkClient: NetworkClient
    let cache: GolfCache

    private static let historicalCacheKeyPrefix = "historical_leaderboard_"
    private static let historicalCacheTTL: TimeInterval = .infinity // Historical data never changes

    init(networkClient: NetworkClient, cache: GolfCache) {
        self.networkClient = networkClient
        self.cache = cache
    }

    /// Fetch leaderboard for a tournament. Not cached — always fresh for current data.
    func fetchLeaderboard(tournamentId: Int) async throws -> Leaderboard {
        logger.debug("Fetching live leaderboard for tournament \(tournamentId)")
        let request = FetchLeaderboardRequest(tournamentId: tournamentId)
        return try await networkClient.execute(request)
    }

    /// Fetch multiple historical leaderboards. Cached indefinitely since historical data does not change.
    func fetchHistoricalLeaderboards(tournamentIds: [Int]) async throws -> [Leaderboard] {
        var leaderboards: [Leaderboard] = []

        for tournamentId in tournamentIds {
            let cacheKey = "\(Self.historicalCacheKeyPrefix)\(tournamentId)"

            if let cached: Leaderboard = await cache.get(forKey: cacheKey) {
                logger.debug("Returning cached historical leaderboard for tournament \(tournamentId)")
                leaderboards.append(cached)
                continue
            }

            let request = FetchLeaderboardRequest(tournamentId: tournamentId)
            let leaderboard = try await networkClient.execute(request)

            await cache.set(leaderboard, forKey: cacheKey, ttl: Self.historicalCacheTTL)
            logger.debug("Fetched and cached historical leaderboard for tournament \(tournamentId)")
            leaderboards.append(leaderboard)
        }

        return leaderboards
    }
}
