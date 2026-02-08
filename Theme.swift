import SwiftUI

enum AppTheme {
    static let background = LinearGradient(
        colors: [Color(red: 0.98, green: 0.95, blue: 0.88), Color(red: 0.86, green: 0.95, blue: 0.98)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let card = Color.white.opacity(0.85)
    static let accent = Color(red: 0.2, green: 0.3, blue: 0.7)
    static let highlight = Color(red: 0.98, green: 0.7, blue: 0.25)

    static func titleFont() -> Font {
        .system(.largeTitle, design: .rounded).weight(.bold)
    }

    static func subtitleFont() -> Font {
        .system(.title3, design: .rounded).weight(.semibold)
    }
}
