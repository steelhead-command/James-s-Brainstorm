import SwiftUI

enum GolfTheme {

    // MARK: - Colors

    static let creamBackground = Color(hex: 0xFAF8F0)
    static let golfGreen = Color(hex: 0x2D5F2D)
    static let darkText = Color(hex: 0x1A1A1A)
    static let birdieRed = Color(hex: 0xC41E3A)
    static let bogeyBlue = Color(hex: 0x4169E1)
    static let eagleGold = Color(hex: 0xDAA520)
    static let parGray = Color(hex: 0x6B7280)
    static let cardBackground = Color.white
    static let cardShadow = Color.black.opacity(0.08)

    // MARK: - Typography

    static let tournamentTitle = Font.system(size: 22, weight: .bold, design: .serif)
    static let venueSubtitle = Font.system(size: 14, weight: .regular, design: .serif)
    static let playerName = Font.system(size: 16, weight: .semibold)
    static let score = Font.system(size: 18, weight: .bold, design: .monospaced)
    static let statLabel = Font.system(size: 12, weight: .medium)
    static let statValue = Font.system(size: 14, weight: .semibold)
    static let caption = Font.system(size: 12, weight: .regular)
    static let sectionHeader = Font.system(size: 18, weight: .bold)

    // MARK: - Spacing

    static let paddingSmall: CGFloat = 8
    static let paddingMedium: CGFloat = 16
    static let paddingLarge: CGFloat = 24
    static let cornerRadius: CGFloat = 12
    static let cardCornerRadius: CGFloat = 16

    // MARK: - Score Color

    static func scoreColor(for score: Double?) -> Color {
        guard let score else { return parGray }
        if score < -1 { return eagleGold }
        if score < 0 { return birdieRed }
        if score == 0 { return parGray }
        return bogeyBlue
    }

    static func scoreColor(forFormatted text: String) -> Color {
        if text == "E" || text == "--" { return parGray }
        if text.hasPrefix("-") {
            let value = Int(text) ?? 0
            return value <= -2 ? eagleGold : birdieRed
        }
        if text.hasPrefix("+") { return bogeyBlue }
        return parGray
    }
}

// MARK: - Color Hex Extension

extension Color {
    init(hex: UInt, opacity: Double = 1.0) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}
