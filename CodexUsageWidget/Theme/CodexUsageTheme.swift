import SwiftUI

struct UsageVisualTheme {
    let providerTitle: String
    let accent: Color
    let secondaryAccent: Color
    let pill: Color
    let subtext: Color
    let progressGradient: LinearGradient
    let widgetBackground: LinearGradient
    let borderGradient: LinearGradient

    static let codex = UsageVisualTheme(
        providerTitle: "Codex",
        accent: Color(red: 0.55, green: 0.72, blue: 1.00),
        secondaryAccent: Color(red: 0.72, green: 0.48, blue: 1.00),
        pill: Color(red: 0.42, green: 0.39, blue: 0.92),
        subtext: Color(red: 0.58, green: 0.61, blue: 0.73),
        progressGradient: LinearGradient(colors: [Color(red: 0.72, green: 0.48, blue: 1.00), Color(red: 0.55, green: 0.72, blue: 1.00)], startPoint: .leading, endPoint: .trailing),
        widgetBackground: LinearGradient(colors: [Color(red: 0.01, green: 0.015, blue: 0.04), Color(red: 0.08, green: 0.10, blue: 0.15), Color(red: 0.02, green: 0.025, blue: 0.06)], startPoint: .topLeading, endPoint: .bottomTrailing),
        borderGradient: LinearGradient(colors: [Color(red: 0.72, green: 0.48, blue: 1.00).opacity(0.65), Color.white.opacity(0.11)], startPoint: .topLeading, endPoint: .bottomTrailing)
    )

    static let claude = UsageVisualTheme(
        providerTitle: "ClaudeCode",
        accent: Color(red: 1.00, green: 0.42, blue: 0.30),
        secondaryAccent: Color(red: 0.95, green: 0.72, blue: 0.38),
        pill: Color(red: 0.44, green: 0.30, blue: 0.42),
        subtext: Color(red: 0.94, green: 0.76, blue: 0.62),
        progressGradient: LinearGradient(colors: [Color(red: 1.00, green: 0.36, blue: 0.25), Color(red: 0.95, green: 0.72, blue: 0.38)], startPoint: .leading, endPoint: .trailing),
        widgetBackground: LinearGradient(colors: [Color(red: 0.02, green: 0.01, blue: 0.01), Color(red: 0.12, green: 0.09, blue: 0.08), Color.black], startPoint: .topLeading, endPoint: .bottomTrailing),
        borderGradient: LinearGradient(colors: [Color(red: 1.00, green: 0.42, blue: 0.30).opacity(0.75), Color.white.opacity(0.10)], startPoint: .topLeading, endPoint: .bottomTrailing)
    )
}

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
