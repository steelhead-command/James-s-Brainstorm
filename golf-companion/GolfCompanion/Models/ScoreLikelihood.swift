import SwiftUI

struct ScoreLikelihood {
    let eagle: Double
    let birdie: Double
    let par: Double
    let bogey: Double
    let doubleBogeyOrWorse: Double

    /// Returns an array of (label, probability, color) tuples for display purposes.
    var displayItems: [(label: String, probability: Double, color: Color)] {
        [
            ("Eagle", eagle, .purple),
            ("Birdie", birdie, .green),
            ("Par", par, .blue),
            ("Bogey", bogey, .orange),
            ("Double Bogey+", doubleBogeyOrWorse, .red)
        ]
    }
}
