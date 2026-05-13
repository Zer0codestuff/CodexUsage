import SwiftUI

struct UsageVisualTheme {
    enum Kind {
        case codex
        case claude
    }

    let kind: Kind
    let providerTitle: String
    let accent: Color
    let secondaryAccent: Color
    let pill: Color
    let pillText: Color
    let subtext: Color
    let currentProgressGradient: LinearGradient
    let weeklyProgressGradient: LinearGradient
    let iconGradient: LinearGradient
    let widgetBackground: Color
    let cardFill: Color
    let cardStroke: Color
    let progressTrack: Color
    let glow: Color

    /// Returns the gradient to use for a progress bar with the given label.
    func progressGradient(for label: String) -> LinearGradient {
        label.localizedCaseInsensitiveContains("week") ? weeklyProgressGradient : currentProgressGradient
    }

    /// Returns the accent color tied to a given progress label, used for shadows / dots.
    func accent(for label: String) -> Color {
        label.localizedCaseInsensitiveContains("week") ? secondaryAccent : accent
    }

    static let codex = UsageVisualTheme(
        kind: .codex,
        providerTitle: "Codex",
        accent: Color(red: 0.62, green: 0.62, blue: 1.00),
        secondaryAccent: Color(red: 0.78, green: 0.70, blue: 1.00),
        pill: Color(red: 0.30, green: 0.27, blue: 0.55),
        pillText: Color(red: 0.86, green: 0.84, blue: 1.00),
        subtext: Color(red: 0.62, green: 0.62, blue: 0.70),
        currentProgressGradient: LinearGradient(
            colors: [Color(red: 0.78, green: 0.70, blue: 1.00), Color(red: 0.58, green: 0.74, blue: 1.00)],
            startPoint: .leading,
            endPoint: .trailing
        ),
        weeklyProgressGradient: LinearGradient(
            colors: [Color(red: 0.78, green: 0.70, blue: 1.00), Color(red: 0.58, green: 0.74, blue: 1.00)],
            startPoint: .leading,
            endPoint: .trailing
        ),
        iconGradient: LinearGradient(
            colors: [Color(red: 0.62, green: 0.55, blue: 1.00), Color(red: 0.48, green: 0.62, blue: 1.00)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        ),
        widgetBackground: .black,
        cardFill: Color(white: 0.10).opacity(0.55),
        cardStroke: Color.white.opacity(0.06),
        progressTrack: Color.white.opacity(0.08),
        glow: Color(red: 0.62, green: 0.55, blue: 1.00).opacity(0.55)
    )

    static let claude = UsageVisualTheme(
        kind: .claude,
        providerTitle: "ClaudeCode",
        accent: Color(red: 1.00, green: 0.42, blue: 0.28),
        secondaryAccent: Color(red: 0.78, green: 0.90, blue: 0.40),
        pill: Color(red: 0.30, green: 0.20, blue: 0.30),
        pillText: Color(red: 0.96, green: 0.86, blue: 0.84),
        subtext: Color(red: 0.74, green: 0.62, blue: 0.58),
        currentProgressGradient: LinearGradient(
            colors: [Color(red: 1.00, green: 0.36, blue: 0.20), Color(red: 1.00, green: 0.52, blue: 0.30)],
            startPoint: .leading,
            endPoint: .trailing
        ),
        weeklyProgressGradient: LinearGradient(
            colors: [Color(red: 0.72, green: 0.88, blue: 0.34), Color(red: 0.86, green: 0.95, blue: 0.45)],
            startPoint: .leading,
            endPoint: .trailing
        ),
        iconGradient: LinearGradient(
            colors: [Color(red: 1.00, green: 0.46, blue: 0.32), Color(red: 1.00, green: 0.36, blue: 0.20)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        ),
        widgetBackground: .black,
        cardFill: Color(white: 0.10).opacity(0.55),
        cardStroke: Color.white.opacity(0.06),
        progressTrack: Color(red: 0.20, green: 0.13, blue: 0.18).opacity(0.85),
        glow: Color(red: 1.00, green: 0.42, blue: 0.28).opacity(0.55)
    )
}

enum AIUsageTrackerTheme {
    static let background = Color.black
    static let card = Color(white: 0.10)
    static let cardBorder = Color.white.opacity(0.06)
    static let text = Color.white
    static let subtext = Color(red: 0.62, green: 0.62, blue: 0.70)
    static let pillText = Color(red: 0.86, green: 0.84, blue: 1.00)
    static let coral = Color(red: 1.00, green: 0.40, blue: 0.32)
}
