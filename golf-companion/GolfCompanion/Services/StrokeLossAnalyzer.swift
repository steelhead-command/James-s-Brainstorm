import Foundation

// MARK: - Protocol

protocol StrokeLossAnalyzerProtocol {
    func analyzeStrokeLoss(holes: [PlayerHole], par: Int) -> [StrokeLossZone]
    func calculateSeverity(troubleRate: Double) -> Double
}

// MARK: - Implementation

class StrokeLossAnalyzer: StrokeLossAnalyzerProtocol {

    /// Analyze historical hole scores to identify where strokes are lost.
    /// This is a simplified heuristic since we don't have shot-level data.
    func calculateSeverity(troubleRate: Double) -> Double {
        min(max(troubleRate, 0), 1)
    }

    func analyzeStrokeLoss(holes: [PlayerHole], par: Int) -> [StrokeLossZone] {
        guard !holes.isEmpty else { return [] }

        let total = Double(holes.count)
        let bogeyOrWorseCount = holes.filter { $0.Bogey || $0.DoubleBogey || $0.WorseThanDoubleBogey }.count
        let bogeyPlusRate = Double(bogeyOrWorseCount) / total

        let severity = calculateSeverity(troubleRate: bogeyPlusRate)

        var zones: [StrokeLossZone] = []

        if par == 3 {
            // Par 3: greenside trouble indicators
            if bogeyPlusRate > 0.30 {
                zones.append(StrokeLossZone(
                    id: UUID(),
                    position: .greensideBunkerLeft,
                    severity: severity,
                    description: String(format: "Bogey+ rate %.0f%% — greenside bunker trouble (left)", bogeyPlusRate * 100)
                ))
                zones.append(StrokeLossZone(
                    id: UUID(),
                    position: .greensideBunkerRight,
                    severity: severity,
                    description: String(format: "Bogey+ rate %.0f%% — greenside bunker trouble (right)", bogeyPlusRate * 100)
                ))
            }
        } else {
            // Par 4/5: fairway and greenside trouble indicators
            if bogeyPlusRate > 0.25 {
                zones.append(StrokeLossZone(
                    id: UUID(),
                    position: .fairwayLeft,
                    severity: severity,
                    description: String(format: "Bogey+ rate %.0f%% — fairway trouble (left)", bogeyPlusRate * 100)
                ))
                zones.append(StrokeLossZone(
                    id: UUID(),
                    position: .fairwayRight,
                    severity: severity,
                    description: String(format: "Bogey+ rate %.0f%% — fairway trouble (right)", bogeyPlusRate * 100)
                ))
                zones.append(StrokeLossZone(
                    id: UUID(),
                    position: .greensideLeft,
                    severity: severity,
                    description: String(format: "Bogey+ rate %.0f%% — greenside trouble (left)", bogeyPlusRate * 100)
                ))
                zones.append(StrokeLossZone(
                    id: UUID(),
                    position: .greensideRight,
                    severity: severity,
                    description: String(format: "Bogey+ rate %.0f%% — greenside trouble (right)", bogeyPlusRate * 100)
                ))
            }
        }

        return zones
    }
}
