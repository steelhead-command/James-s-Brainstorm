import SwiftUI

struct TournamentHeader: View {
    let tournament: Tournament

    var body: some View {
        VStack(alignment: .leading, spacing: GolfTheme.paddingSmall) {
            Text(tournament.Name)
                .font(GolfTheme.tournamentTitle)
                .foregroundColor(GolfTheme.darkText)

            if let venue = tournament.Venue {
                Text(venue)
                    .font(GolfTheme.venueSubtitle)
                    .foregroundColor(GolfTheme.parGray)
            }

            HStack(spacing: GolfTheme.paddingMedium) {
                if let start = tournament.StartDate, let end = tournament.EndDate {
                    Label(formatDateRange(start: start, end: end), systemImage: "calendar")
                        .font(GolfTheme.caption)
                        .foregroundColor(GolfTheme.parGray)
                }

                if let par = tournament.Par {
                    Label("Par \(par)", systemImage: "flag.fill")
                        .font(GolfTheme.caption)
                        .foregroundColor(GolfTheme.golfGreen)
                }

                if let yards = tournament.Yards {
                    Label("\(yards) yds", systemImage: "ruler")
                        .font(GolfTheme.caption)
                        .foregroundColor(GolfTheme.parGray)
                }
            }
        }
        .padding(GolfTheme.paddingMedium)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(GolfTheme.creamBackground)
        .cornerRadius(GolfTheme.cardCornerRadius)
    }

    private func formatDateRange(start: String, end: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        formatter.locale = Locale(identifier: "en_US_POSIX")

        let display = DateFormatter()
        display.dateFormat = "MMM d"

        guard let startDate = formatter.date(from: start) else { return "" }
        let startStr = display.string(from: startDate)

        guard let endDate = formatter.date(from: end) else { return startStr }
        let endStr = display.string(from: endDate)

        return "\(startStr) – \(endStr)"
    }
}
