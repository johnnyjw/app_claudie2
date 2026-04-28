import SwiftUI

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:  (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:  (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:  (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - App Palette

extension Color {
    static let appBackground  = Color(hex: "080C18")
    static let cardBackground = Color(hex: "0D1526")
    static let cardBorder     = Color(hex: "1A2E50")
    static let accentBlue     = Color(hex: "0A84FF")
    static let accentGreen    = Color(hex: "32D74B")
    static let accentRed      = Color(hex: "FF453A")
    static let textSecondary  = Color(hex: "6E8BAE")
    static let progressTrack  = Color(hex: "182035")
}
