import SwiftUI

enum CodexUsageTheme {
    static let background = Color(red: 0.02, green: 0.03, blue: 0.07)
    static let panel = Color(red: 0.08, green: 0.10, blue: 0.15)
    static let card = Color(red: 0.11, green: 0.13, blue: 0.18)
    static let cardBorder = Color.white.opacity(0.11)
    static let coral = Color(red: 1.00, green: 0.36, blue: 0.28)
    static let orange = Color(red: 1.00, green: 0.58, blue: 0.33)
    static let lime = Color(red: 0.78, green: 0.92, blue: 0.36)
    static let purple = Color(red: 0.42, green: 0.39, blue: 0.92)
    static let violet = Color(red: 0.72, green: 0.48, blue: 1.00)
    static let blue = Color(red: 0.55, green: 0.72, blue: 1.00)
    static let text = Color.white
    static let subtext = Color(red: 0.58, green: 0.61, blue: 0.73)
    static let pillText = Color(red: 0.84, green: 0.82, blue: 1.00)

    static let widgetBackground = LinearGradient(
        colors: [Color(red: 0.01, green: 0.015, blue: 0.04), Color(red: 0.08, green: 0.10, blue: 0.15), Color(red: 0.02, green: 0.025, blue: 0.06)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let progressGradient = LinearGradient(
        colors: [violet, blue],
        startPoint: .leading,
        endPoint: .trailing
    )

    static let iconGradient = LinearGradient(
        colors: [Color(red: 0.35, green: 0.35, blue: 1.00), Color(red: 0.42, green: 0.22, blue: 0.95)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}
