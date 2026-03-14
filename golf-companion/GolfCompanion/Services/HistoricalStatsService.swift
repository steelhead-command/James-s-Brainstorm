import Foundation

// MARK: - Protocol

protocol HistoricalStatsServiceProtocol {
    func computeHoleStats(playerHoles: [[PlayerHole]], holePar: Int, holeNumber: Int) -> HoleHistoricalStats
}

// MARK: - Implementation

class HistoricalStatsService: HistoricalStatsServiceProtocol {
    let calculator: ScoreLikelihoodCalculatorProtocol
    let strokeLossAnalyzer: StrokeLossAnalyzerProtocol

    init(calculator: ScoreLikelihoodCalculatorProtocol, strokeLossAnalyzer: StrokeLossAnalyzerProtocol) {
        self.calculator = calculator
        self.strokeLossAnalyzer = strokeLossAnalyzer
    }

    /// Flatten all PlayerHole arrays and compute aggregate stats for a single hole.
    func computeHoleStats(playerHoles: [[PlayerHole]], holePar: Int, holeNumber: Int) -> HoleHistoricalStats {
        let allHoles = playerHoles.flatMap { $0 }

        let scoreLikelihood = calculator.calculate(from: allHoles)

        let sampleSize = allHoles.count
        let averageScore: Double
        if sampleSize > 0 {
            averageScore = allHoles.map { Double($0.Score) }.reduce(0, +) / Double(sampleSize)
        } else {
            averageScore = Double(holePar)
        }

        return HoleHistoricalStats(
            holeNumber: holeNumber,
            par: holePar,
            averageScore: averageScore,
            birdiePercentage: scoreLikelihood.birdie * 100,
            parPercentage: scoreLikelihood.par * 100,
            bogeyPercentage: scoreLikelihood.bogey * 100,
            doubleBogeyOrWorsePercentage: scoreLikelihood.doubleBogeyOrWorse * 100,
            eaglePercentage: scoreLikelihood.eagle * 100,
            scoreLikelihood: scoreLikelihood,
            sampleSize: sampleSize
        )
    }
}
