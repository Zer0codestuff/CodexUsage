import SwiftUI

struct QuotaProgressBar: View {
    let percent: Int
    let height: CGFloat
    let gradient: LinearGradient
    let accent: Color
    let trackColor: Color

    init(
        percent: Int,
        height: CGFloat = 8,
        gradient: LinearGradient,
        accent: Color,
        trackColor: Color = Color.white.opacity(0.08)
    ) {
        self.percent = percent
        self.height = height
        self.gradient = gradient
        self.accent = accent
        self.trackColor = trackColor
    }

    /// Convenience initialiser that reads everything from a theme + label.
    init(percent: Int, height: CGFloat = 8, theme: UsageVisualTheme, label: String = "current") {
        self.init(
            percent: percent,
            height: height,
            gradient: theme.progressGradient(for: label),
            accent: theme.accent(for: label),
            trackColor: theme.progressTrack
        )
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(trackColor)
                Capsule()
                    .fill(gradient)
                    .frame(width: max(height, proxy.size.width * CGFloat(max(0, min(percent, 100))) / 100))
                    .shadow(color: accent.opacity(0.35), radius: height * 0.6, x: 0, y: 0)
            }
        }
        .frame(height: height)
    }
}
