import SwiftUI

struct PlayerExpandedRow: View {
    let player: PlayerTournament

    var body: some View {
        VStack(alignment: .leading, spacing: GolfTheme.paddingSmall) {
            Divider()

            // Round-by-round scores
            if let rounds = player.Rounds, !rounds.isEmpty {
                HStack(spacing: GolfTheme.paddingMedium) {
                    ForEach(rounds.sorted { $0.Number < $1.Number }, id: \.PlayerRoundID) { round in
                        VStack(spacing: 4) {
                            Text("R\(round.Number)")
                                .font(GolfTheme.caption)
                                .foregroundColor(GolfTheme.parGray)
                            if let score = round.Score {
                                Text("\(score)")
                                    .font(GolfTheme.statValue)
                                    .foregroundColor(GolfTheme.darkText)
                            }
                        }
                    }
                }
            }

            // Key stats
            HStack(spacing: GolfTheme.paddingMedium) {
                if let birdies = player.Birdies {
                    StatBadge(label: "Birdies", value: "\(Int(birdies))", color: GolfTheme.birdieRed)
                }
                if let bogeys = player.Bogeys {
                    StatBadge(label: "Bogeys", value: "\(Int(bogeys))", color: GolfTheme.bogeyBlue)
                }
                if let eagles = player.Eagles, eagles > 0 {
                    StatBadge(label: "Eagles", value: "\(Int(eagles))", color: GolfTheme.eagleGold)
                }
            }
        }
        .padding(.horizontal, GolfTheme.paddingMedium)
        .padding(.bottom, GolfTheme.paddingSmall)
    }
}

struct StatBadge: View {
    let label: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(GolfTheme.statValue)
                .foregroundColor(color)
            Text(label)
                .font(GolfTheme.caption)
                .foregroundColor(GolfTheme.parGray)
        }
    }
}
