import SwiftUI

extension Color {
    // Brand / iOS system palette
    static let arPrimary     = Color(hex: "007AFF")
    static let arSuccess     = Color(hex: "34C759")
    static let arWarning     = Color(hex: "FF9500")
    static let arPurple      = Color(hex: "AF52DE")
    static let arPink        = Color(hex: "FF2D55")
    static let arDestructive = Color(hex: "FF3B30")

    // Backgrounds
    static let arBackground  = Color(hex: "111111") // kept for components; use LinearGradient.arBg for full screens
    static let arCardTop     = Color(hex: "2c2c2c")
    static let arCard        = Color(hex: "1e1e1e")
    static let arCardBot     = Color(hex: "161616")
    static let arInputBg     = Color(hex: "1a1a1a")
    static let arInputBgDark = Color(hex: "141414")

    // Text
    static let arText        = Color(hex: "f0f0f0")
    static let arTextSub     = Color(hex: "888888")
    static let arTextMuted   = Color(hex: "555555")

    init(hex: String) {
        let h = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: h).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch h.count {
        case 3:  (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:  (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:  (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB,
                  red: Double(r) / 255,
                  green: Double(g) / 255,
                  blue: Double(b) / 255,
                  opacity: Double(a) / 255)
    }
}

// MARK: - Full-screen background gradient (dark grey → black)

extension LinearGradient {
    static let arBg = LinearGradient(
        colors: [Color(hex: "1c1c1c"), Color(hex: "0e0e0e"), .black],
        startPoint: .top,
        endPoint: .bottom
    )
}
