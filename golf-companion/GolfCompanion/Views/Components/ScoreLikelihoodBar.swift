import SwiftUI

struct ScoreLikelihoodBar: View {
    let likelihood: ScoreLikelihood

    private var segments: [(label: String, value: Double, color: Color)] {
        [
            ("Eagle", likelihood.eagle, GolfTheme.eagleGold),
            ("Birdie", likelihood.birdie, GolfTheme.birdieRed),
            ("Par", likelihood.par, GolfTheme.parGray),
            ("Bogey", likelihood.bogey, GolfTheme.bogeyBlue),
            ("2Bog+", likelihood.doubleBogeyOrWorse, .red),
        ].filter { $0.value > 0.01 }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            GeometryReader { geometry in
                HStack(spacing: 1) {
                    ForEach(segments.indices, id: \.self) { index in
                        let segment = segments[index]
                        let width = geometry.size.width * segment.value

                        Rectangle()
                            .fill(segment.color)
                            .frame(width: max(width, 2))
                            .overlay {
                                if width > 30 {
                                    Text("\(Int(segment.value * 100))%")
                                        .font(.system(size: 9, weight: .bold))
                                        .foregroundColor(.white)
                                }
                            }
                    }
                }
                .cornerRadius(4)
            }
            .frame(height: 20)

            // Legend
            HStack(spacing: GolfTheme.paddingSmall) {
                ForEach(segments.indices, id: \.self) { index in
                    let segment = segments[index]
                    HStack(spacing: 2) {
                        Circle()
                            .fill(segment.color)
                            .frame(width: 6, height: 6)
                        Text(segment.label)
                            .font(.system(size: 9))
                            .foregroundColor(GolfTheme.parGray)
                    }
                }
            }
        }
    }
}
