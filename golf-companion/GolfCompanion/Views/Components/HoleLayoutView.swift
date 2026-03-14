import SwiftUI

struct HoleLayoutView: View {
    let layout: HoleLayout

    var body: some View {
        ZStack {
            // Simplified hole shape
            VStack(spacing: 0) {
                // Green
                Ellipse()
                    .fill(Color.green.opacity(0.3))
                    .frame(width: 60, height: 40)

                // Fairway
                if layout.par >= 4 {
                    Rectangle()
                        .fill(Color.green.opacity(0.2))
                        .frame(width: 30, height: layout.par == 5 ? 80 : 50)
                }

                // Tee box
                Rectangle()
                    .fill(Color.green.opacity(0.4))
                    .frame(width: 20, height: 8)
            }

            // Stroke loss zones
            ForEach(layout.strokeLossZones) { zone in
                Circle()
                    .fill(Color.red.opacity(zone.severity * 0.7))
                    .frame(width: 16 + zone.severity * 12, height: 16 + zone.severity * 12)
                    .offset(zoneOffset(zone.position))
            }
        }
        .frame(width: 100, height: layout.par >= 5 ? 140 : layout.par >= 4 ? 110 : 60)
    }

    private func zoneOffset(_ position: ZonePosition) -> CGSize {
        switch position {
        case .greensideLeft: return CGSize(width: -30, height: -30)
        case .greensideRight: return CGSize(width: 30, height: -30)
        case .greensideFront: return CGSize(width: 0, height: -15)
        case .greensideBack: return CGSize(width: 0, height: -45)
        case .greensideBunkerLeft: return CGSize(width: -35, height: -25)
        case .greensideBunkerRight: return CGSize(width: 35, height: -25)
        case .fairwayLeft: return CGSize(width: -25, height: 10)
        case .fairwayRight: return CGSize(width: 25, height: 10)
        case .bunkerLeft: return CGSize(width: -30, height: 0)
        case .bunkerRight: return CGSize(width: 30, height: 0)
        case .water: return CGSize(width: 0, height: 5)
        case .teeBox: return CGSize(width: 0, height: 40)
        }
    }
}
