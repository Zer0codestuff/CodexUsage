import SwiftUI

struct QuotaCardView: View {
    let label: String
    let percent: Int
    let resetAt: Date?
    let accent: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .firstTextBaseline) {
                Text("\(percent)%")
                    .font(.system(.title3, design: .rounded).weight(.heavy))
                    .foregroundStyle(CodexUsageTheme.text)
                Spacer(minLength: 4)
                Text(label)
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(Capsule().fill(CodexUsageTheme.purple.opacity(0.85)))
            }
            QuotaProgressBar(percent: percent, color: accent)
            Text("Resets in \(RelativeResetFormatter.string(until: resetAt))")
                .font(.system(size: 10, weight: .semibold, design: .rounded))
                .foregroundStyle(CodexUsageTheme.subtext)
                .lineLimit(1)
        }
        .padding(8)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(CodexUsageTheme.card)
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(CodexUsageTheme.cardBorder, lineWidth: 1))
        )
    }
}
