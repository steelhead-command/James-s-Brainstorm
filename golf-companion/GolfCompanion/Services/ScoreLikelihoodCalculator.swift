import Foundation

// MARK: - Protocol

protocol ScoreLikelihoodCalculatorProtocol {
    func calculate(from holes: [PlayerHole]) -> ScoreLikelihood
}

// MARK: - Implementation

class ScoreLikelihoodCalculator: ScoreLikelihoodCalculatorProtocol {

    /// Given an array of PlayerHole scores for the same hole across multiple rounds/years,
    /// compute the probability distribution by counting occurrences and dividing by total.
    func calculate(from holes: [PlayerHole]) -> ScoreLikelihood {
        guard !holes.isEmpty else {
            return ScoreLikelihood(
                eagle: 0,
                birdie: 0,
                par: 0,
                bogey: 0,
                doubleBogeyOrWorse: 0
            )
        }

        let total = Double(holes.count)

        let eagleCount = Double(holes.filter { $0.Eagle || $0.DoubleEagle }.count)
        let birdieCount = Double(holes.filter { $0.Birdie }.count)
        let parCount = Double(holes.filter { $0.IsPar }.count)
        let bogeyCount = Double(holes.filter { $0.Bogey }.count)
        let doubleBogeyOrWorseCount = Double(holes.filter { $0.DoubleBogey || $0.WorseThanDoubleBogey }.count)

        return ScoreLikelihood(
            eagle: eagleCount / total,
            birdie: birdieCount / total,
            par: parCount / total,
            bogey: bogeyCount / total,
            doubleBogeyOrWorse: doubleBogeyOrWorseCount / total
        )
    }
}
