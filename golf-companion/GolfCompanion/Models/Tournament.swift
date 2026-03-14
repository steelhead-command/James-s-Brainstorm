import Foundation

struct Tournament: Codable, Identifiable {
    let TournamentID: Int
    let Name: String
    let Season: Int
    let StartDate: String?
    let EndDate: String?
    let Venue: String?
    let Location: String?
    let Par: Int?
    let Yards: Int?
    let Purse: Double?
    let City: String?
    let State: String?
    let ZipCode: String?
    let Country: String?
    let TimeZone: String?
    let Format: String?

    var id: Int { TournamentID }

    // MARK: - Computed Properties

    private static let isoFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    private static let fallbackFormatter: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter
    }()

    private static func parseDate(_ string: String?) -> Date? {
        guard let string else { return nil }
        return isoFormatter.date(from: string)
            ?? fallbackFormatter.date(from: string)
    }

    var startDateParsed: Date? {
        Self.parseDate(StartDate)
    }

    var endDateParsed: Date? {
        Self.parseDate(EndDate)
    }

    var isActive: Bool {
        let now = Date()
        guard let start = startDateParsed else { return false }
        let end = endDateParsed ?? start
        return now >= start && now <= end
    }
}
