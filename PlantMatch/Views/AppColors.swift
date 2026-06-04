import SwiftUI

// MARK: – Farbpalette

enum AppColors {
    static let primary         = Color(hex: "#1A3C34")   // Tiefes Waldgrün
    static let background      = Color(hex: "#F5F0E8")   // Warmes Creme
    static let accent          = Color(hex: "#8FAF88")   // Sanftes Salbeigrün
    static let surface         = Color(hex: "#EDE7D9")   // Heller Creme-Ton
    static let cardBackground  = Color.white.opacity(0.88)

    static let text            = Color(hex: "#1C1C1E")
    static let textSecondary   = Color(hex: "#6B6B6B")

    // Eignungsfarben
    static let ideal           = Color(hex: "#2D6A4F")
    static let moeglich        = Color(hex: "#C17D11")
    static let nichtEmpfohlen  = Color(hex: "#B5351A")
}

extension Suitability {
    var color: Color {
        switch self {
        case .ideal:           return AppColors.ideal
        case .moeglich:        return AppColors.moeglich
        case .nicht_empfohlen: return AppColors.nichtEmpfohlen
        }
    }
}

// MARK: – Hex-Init

extension Color {
    init(hex: String) {
        let raw = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: raw).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch raw.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 128, 0)
        }
        self.init(.sRGB,
                  red:     Double(r) / 255,
                  green:   Double(g) / 255,
                  blue:    Double(b) / 255,
                  opacity: Double(a) / 255)
    }
}
