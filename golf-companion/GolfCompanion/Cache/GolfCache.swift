import Foundation
import os.log

private let logger = Logger(subsystem: "com.jamesbrainstorms.golfcompanion", category: "cache")

// MARK: - Golf Cache

@MainActor
class GolfCache {
    static let shared = GolfCache()

    private var cache: [String: CachedEntry] = [:]

    struct CachedEntry {
        let data: Any
        let timestamp: Date
        let ttl: TimeInterval

        var isExpired: Bool {
            Date().timeIntervalSince(timestamp) > ttl
        }
    }

    init() {}

    func get<T>(forKey key: String) -> T? {
        guard let entry = cache[key] else {
            logger.debug("Cache miss for key: \(key)")
            return nil
        }

        if entry.isExpired {
            logger.debug("Cache expired for key: \(key)")
            cache.removeValue(forKey: key)
            return nil
        }

        logger.debug("Cache hit for key: \(key)")
        return entry.data as? T
    }

    func set<T>(_ value: T, forKey key: String, ttl: TimeInterval) {
        logger.debug("Cache set for key: \(key), TTL: \(ttl)s")
        cache[key] = CachedEntry(data: value, timestamp: Date(), ttl: ttl)
    }

    func invalidate(forKey key: String) {
        logger.debug("Cache invalidated for key: \(key)")
        cache.removeValue(forKey: key)
    }

    func clearAll() {
        logger.debug("Cache cleared")
        cache.removeAll()
    }
}
