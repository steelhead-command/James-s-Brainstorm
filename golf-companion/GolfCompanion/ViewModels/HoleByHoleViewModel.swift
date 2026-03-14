import Foundation
import os.log

private let logger = Logger(subsystem: "com.jamesbrainstorms.golfcompanion", category: "HoleByHoleVM")

@MainActor
class HoleByHoleViewModel: ObservableObject {
    @Published var holeStats: [HoleHistoricalStats] = []
    @Published var holeLayouts: [HoleLayout] = []
    @Published var isLoading = false

    let player: PlayerTournament
    private let historicalLeaderboards: [Leaderboard]
    private let historicalStatsService: HistoricalStatsServiceProtocol
    private let strokeLossAnalyzer: StrokeLossAnalyzerProtocol

    init(
        player: PlayerTournament,
        historicalLeaderboards: [Leaderboard],
        historicalStatsService: HistoricalStatsServiceProtocol,
        strokeLossAnalyzer: StrokeLossAnalyzerProtocol
    ) {
        self.player = player
        self.historicalLeaderboards = historicalLeaderboards
        self.historicalStatsService = historicalStatsService
        self.strokeLossAnalyzer = strokeLossAnalyzer
    }

    func computeStats() {
        isLoading = true

        var stats: [HoleHistoricalStats] = []
        var layouts: [HoleLayout] = []

        for holeNumber in 1...18 {
            let holesForNumber = collectHoles(number: holeNumber)
            let par = holesForNumber.first?.Par ?? 4

            let holeStat = historicalStatsService.computeHoleStats(
                playerHoles: [holesForNumber],
                holePar: par,
                holeNumber: holeNumber
            )
            stats.append(holeStat)

            let zones = strokeLossAnalyzer.analyzeStrokeLoss(holes: holesForNumber, par: par)
            layouts.append(HoleLayout(holeNumber: holeNumber, par: par, yards: nil, strokeLossZones: zones))
        }

        holeStats = stats
        holeLayouts = layouts
        isLoading = false

        logger.debug("Computed stats for \(stats.count) holes")
    }

    private func collectHoles(number: Int) -> [PlayerHole] {
        historicalLeaderboards.flatMap { leaderboard in
            leaderboard.Players
                .filter { $0.PlayerID == player.PlayerID }
                .flatMap { $0.Rounds ?? [] }
                .flatMap { $0.Holes ?? [] }
                .filter { $0.Number == number }
        }
    }
}
