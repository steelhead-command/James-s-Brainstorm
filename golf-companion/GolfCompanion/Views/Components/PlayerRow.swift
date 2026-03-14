import SwiftUI

struct PlayerRow: View {
    let player: PlayerTournament
    let isExpanded: Bool
    let onTap: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Button(action: onTap) {
                HStack(spacing: GolfTheme.paddingSmall) {
                    // Rank
                    Text(player.Rank.map { "\($0)" } ?? "–")
                        .font(GolfTheme.statValue)
                        .foregroundColor(GolfTheme.parGray)
                        .frame(width: 32, alignment: .center)

                    // Flag
                    NationalityFlag(countryCode: player.Country)

                    // Name
                    Text(player.Name ?? "Unknown")
                        .font(GolfTheme.playerName)
                        .foregroundColor(GolfTheme.darkText)
                        .lineLimit(1)

                    Spacer()

                    // Score
                    Text(player.formattedScore)
                        .font(GolfTheme.score)
                        .foregroundColor(GolfTheme.scoreColor(forFormatted: player.formattedScore))

                    // Thru
                    if let thru = player.TotalThrough {
                        Text(thru >= 18 ? "F" : "\(thru)")
                            .font(GolfTheme.caption)
                            .foregroundColor(GolfTheme.parGray)
                            .frame(width: 28, alignment: .trailing)
                    }

                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundColor(GolfTheme.parGray)
                }
                .padding(.horizontal, GolfTheme.paddingMedium)
                .padding(.vertical, GolfTheme.paddingSmall + 4)
            }
            .buttonStyle(.plain)

            if isExpanded {
                PlayerExpandedRow(player: player)
            }
        }
        .background(GolfTheme.cardBackground)
    }
}
