import SwiftUI

struct HoleByHoleView: View {
    @ObservedObject var viewModel: HoleByHoleViewModel

    var body: some View {
        ScrollView {
            LazyVStack(spacing: GolfTheme.paddingMedium) {
                ForEach(viewModel.holeStats) { holeStat in
                    holeCard(stat: holeStat)
                }
            }
            .padding(GolfTheme.paddingMedium)
        }
        .background(GolfTheme.creamBackground.ignoresSafeArea())
        .navigationTitle("Hole by Hole")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.computeStats()
        }
    }

    private func holeCard(stat: HoleHistoricalStats) -> some View {
        VStack(alignment: .leading, spacing: GolfTheme.paddingSmall) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Hole \(stat.holeNumber)")
                        .font(GolfTheme.sectionHeader)
                        .foregroundColor(GolfTheme.darkText)
                    Text("Par \(stat.par)")
                        .font(GolfTheme.caption)
                        .foregroundColor(GolfTheme.parGray)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text(String(format: "Avg: %.2f", stat.averageScore))
                        .font(GolfTheme.statValue)
                        .foregroundColor(GolfTheme.darkText)
                    let toPar = stat.averageToPar
                    Text(toPar >= 0 ? String(format: "+%.2f", toPar) : String(format: "%.2f", toPar))
                        .font(GolfTheme.caption)
                        .foregroundColor(toPar > 0 ? GolfTheme.bogeyBlue : toPar < 0 ? GolfTheme.birdieRed : GolfTheme.parGray)
                }
            }

            // Hole layout diagram
            if let layout = viewModel.holeLayouts.first(where: { $0.holeNumber == stat.holeNumber }) {
                HStack {
                    Spacer()
                    HoleLayoutView(layout: layout)
                    Spacer()
                }
            }

            // Score distribution bar
            ScoreLikelihoodBar(likelihood: stat.scoreLikelihood)

            // Sample size
            Text("\(stat.sampleSize) rounds analyzed")
                .font(GolfTheme.caption)
                .foregroundColor(GolfTheme.parGray)
        }
        .padding(GolfTheme.paddingMedium)
        .background(GolfTheme.cardBackground)
        .cornerRadius(GolfTheme.cardCornerRadius)
        .shadow(color: GolfTheme.cardShadow, radius: 4, y: 2)
    }
}
