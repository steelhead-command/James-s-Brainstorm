import Foundation

struct HoleHistoricalStats: Identifiable {
    let holeNumber: Int
    let par: Int
    let averageScore: Double
    let birdiePercentage: Double
    let parPercentage: Double
    let bogeyPercentage: Double
    let doubleBogeyOrWorsePercentage: Double
    let eaglePercentage: Double
    let scoreLikelihood: ScoreLikelihood
    let sampleSize: Int

    var id: Int { holeNumber }

    var averageToPar: Double {
        averageScore - Double(par)
    }
}
