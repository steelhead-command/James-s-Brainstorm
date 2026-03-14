import Foundation
import os.log

private let logger = Logger(subsystem: "com.jamesbrainstorms.golfcompanion", category: "TournamentRepository")

// MARK: - Protocol

protocol TournamentRepositoryProtocol {
    func fetchCurrentSeason() async throws -> Int
    func fetchTournaments(season: Int) async throws -> [Tournament]
    func detectCurrentTournament() async throws -> Tournament?
}

// MARK: - Implementation

class TournamentRepository: TournamentRepositoryProtocol {
    let networkClient: NetworkClient
    let cache: GolfCache
    let detectionService: TournamentDetectionServiceProtocol

    private static let seasonCacheKey = "currentSeason"
    private static let tournamentsCacheKeyPrefix = "tournaments_"
    private static let cacheTTL: TimeInterval = 24 * 60 * 60 // 24 hours

    init(networkClient: NetworkClient, cache: GolfCache, detectionService: TournamentDetectionServiceProtocol) {
        self.networkClient = networkClient
        self.cache = cache
        self.detectionService = detectionService
    }

    func fetchCurrentSeason() async throws -> Int {
        if let cached: Int = await cache.get(forKey: Self.seasonCacheKey) {
            logger.debug("Returning cached season")
            return cached
        }

        let request = FetchCurrentSeasonRequest()
        let season = try await networkClient.execute(request)

        await cache.set(season, forKey: Self.seasonCacheKey, ttl: Self.cacheTTL)
        logger.debug("Fetched and cached season: \(season)")
        return season
    }

    func fetchTournaments(season: Int) async throws -> [Tournament] {
        let cacheKey = "\(Self.tournamentsCacheKeyPrefix)\(season)"

        if let cached: [Tournament] = await cache.get(forKey: cacheKey) {
            logger.debug("Returning cached tournaments for season \(season)")
            return cached
        }

        let request = FetchTournamentsRequest(season: season)
        let tournaments = try await networkClient.execute(request)

        await cache.set(tournaments, forKey: cacheKey, ttl: Self.cacheTTL)
        logger.debug("Fetched and cached \(tournaments.count) tournaments for season \(season)")
        return tournaments
    }

    func detectCurrentTournament() async throws -> Tournament? {
        let season = try await fetchCurrentSeason()
        let tournaments = try await fetchTournaments(season: season)
        return detectionService.detectCurrentTournament(from: tournaments, on: Date())
    }
}
