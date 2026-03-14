import Foundation
import os.log

private let logger = Logger(subsystem: "com.jamesbrainstorms.golfcompanion", category: "TournamentDetection")

// MARK: - Protocol

protocol TournamentDetectionServiceProtocol {
    func detectCurrentTournament(from tournaments: [Tournament], on date: Date) -> Tournament?
    func findNextTournament(from tournaments: [Tournament], after date: Date) -> Tournament?
}

// MARK: - Implementation

class TournamentDetectionService: TournamentDetectionServiceProtocol {

    // Handles "2026-04-09T00:00:00" format (ISO 8601 without timezone)
    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: "UTC")
        return formatter
    }()

    func detectCurrentTournament(from tournaments: [Tournament], on date: Date) -> Tournament? {
        for tournament in tournaments {
            guard let start = parseDate(tournament.StartDate) else { continue }
            let end = parseDate(tournament.EndDate) ?? start

            // Add 1-day buffer after EndDate for final round delays
            let bufferedEnd = Calendar.current.date(byAdding: .day, value: 1, to: end) ?? end

            if date >= start && date <= bufferedEnd {
                logger.debug("Detected current tournament: \(tournament.Name)")
                return tournament
            }
        }

        logger.debug("No current tournament found for \(date)")
        return nil
    }

    func findNextTournament(from tournaments: [Tournament], after date: Date) -> Tournament? {
        let futureTournaments = tournaments
            .compactMap { tournament -> (Tournament, Date)? in
                guard let start = parseDate(tournament.StartDate) else { return nil }
                guard start > date else { return nil }
                return (tournament, start)
            }
            .sorted { $0.1 < $1.1 }

        let next = futureTournaments.first?.0
        if let next {
            logger.debug("Next tournament: \(next.Name)")
        } else {
            logger.debug("No upcoming tournament found after \(date)")
        }
        return next
    }

    // MARK: - Private

    private func parseDate(_ dateString: String?) -> Date? {
        guard let dateString else { return nil }
        return Self.dateFormatter.date(from: dateString)
    }
}
