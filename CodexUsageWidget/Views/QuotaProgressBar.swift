import SwiftUI

struct QuotaProgressBar: View {
    let percent: Int
    let isCompact: Bool
    let theme: UsageVisualTheme

    init(percent: Int, isCompact: Bool, theme: UsageVisualTheme = .codex) {
        self.percent = percent
        self.isCompact = isCompact
        self.theme = theme
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.08))
                Capsule()
                    .fill(theme.progressGradient)
                    .frame(width: max(4, proxy.size.width * CGFloat(max(0, min(percent, 100))) / 100))
                    .shadow(color: theme.accent.opacity(0.45), radius: 5, x: 0, y: 0)
            }
        }
        .frame(height: isCompact ? 6 : 10)
    }
}
