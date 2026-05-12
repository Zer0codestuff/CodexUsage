import SwiftUI

struct QuotaCardView: View {
    let label: String
    let percent: Int
    let resetAt: Date?
    let isCompact: Bool
    let theme: UsageVisualTheme

    init(label: String, percent: Int, resetAt: Date?, isCompact: Bool, theme: UsageVisualTheme = .codex) {
        self.label = label
        self.percent = percent
        self.resetAt = resetAt
        self.isCompact = isCompact
        self.theme = theme
    }

    var body: some View {
        VStack(alignment: .leading, spacing: isCompact ? 7 : 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("\(percent)%")
                    .font(.system(size: isCompact ? 26 : 44, weight: .bold, design: .rounded))
                    .foregroundStyle(CodexUsageTheme.text)
                Spacer(minLength: 4)
                Text(label)
                    .font(.system(size: isCompact ? 12 : 18, weight: .bold, design: .rounded))
                    .foregroundStyle(CodexUsageTheme.pillText)
                    .padding(.horizontal, isCompact ? 10 : 18)
                    .padding(.vertical, isCompact ? 4 : 8)
                    .background(Capsule().fill(theme.pill.opacity(0.44)))
            }
            QuotaProgressBar(percent: percent, isCompact: isCompact, theme: theme)
            Text("Resets in \(RelativeResetFormatter.string(until: resetAt))")
                .font(.system(size: isCompact ? 12 : 18, weight: .medium, design: .rounded))
                .foregroundStyle(theme.subtext)
                .lineLimit(1)
        }
        .padding(isCompact ? 10 : 20)
        .background(
            RoundedRectangle(cornerRadius: isCompact ? 14 : 22)
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.06), CodexUsageTheme.card.opacity(0.76)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(RoundedRectangle(cornerRadius: isCompact ? 14 : 22).stroke(CodexUsageTheme.cardBorder, lineWidth: 1))
        )
    }
}
