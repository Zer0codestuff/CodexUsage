import SwiftUI

struct QuotaCardView: View {
    enum SizeClass {
        case small
        case medium
        case large
    }

    let label: String
    let icon: String?
    let percent: Int
    let resetAt: Date?
    let sizeClass: SizeClass
    let theme: UsageVisualTheme

    init(label: String, icon: String? = nil, percent: Int, resetAt: Date?, sizeClass: SizeClass, theme: UsageVisualTheme = .codex) {
        self.label = label
        self.icon = icon
        self.percent = percent
        self.resetAt = resetAt
        self.sizeClass = sizeClass
        self.theme = theme
    }

    var body: some View {
        VStack(alignment: .leading, spacing: spacing) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("\(percent)%")
                    .font(.system(size: percentFontSize, weight: .bold, design: .rounded))
                    .foregroundStyle(AIUsageTrackerTheme.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Spacer(minLength: 4)
                pillView
            }

            QuotaProgressBar(percent: percent, height: progressHeight, gradient: theme.progressGradient(for: label), accent: theme.accent(for: label), trackColor: theme.progressTrack)

            HStack(spacing: 4) {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: resetFontSize * 0.95, weight: .medium))
                    .foregroundStyle(theme.subtext.opacity(0.85))
                Text(RelativeResetFormatter.string(until: resetAt))
                    .font(.system(size: resetFontSize, weight: .regular, design: .rounded))
                    .foregroundStyle(theme.subtext)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
        .padding(cardPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: cardCornerRadius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.045), Color.white.opacity(0.02)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: cardCornerRadius, style: .continuous)
                        .stroke(theme.cardStroke, lineWidth: 1)
                )
        )
    }

    @ViewBuilder
    private var pillView: some View {
        HStack(spacing: pillIconSpacing) {
            if let icon {
                Image(systemName: icon)
                    .font(.system(size: pillFontSize * 0.85, weight: .semibold))
                    .foregroundStyle(theme.pillText)
            }
            Text(label)
                .font(.system(size: pillFontSize, weight: .medium, design: .rounded))
                .foregroundStyle(theme.pillText)
                .lineLimit(1)
                .fixedSize()
        }
        .padding(.horizontal, pillHPadding)
        .padding(.vertical, pillVPadding)
        .background(
            Capsule()
                .fill(theme.pill.opacity(0.55))
                .overlay(Capsule().stroke(theme.accent.opacity(0.18), lineWidth: 1))
        )
    }

    private var spacing: CGFloat {
        switch sizeClass {
        case .small: return 4
        case .medium: return 5
        case .large: return 10
        }
    }

    private var percentFontSize: CGFloat {
        switch sizeClass {
        case .small: return 20
        case .medium: return 22
        case .large: return 36
        }
    }

    private var pillFontSize: CGFloat {
        switch sizeClass {
        case .small: return 9
        case .medium: return 10
        case .large: return 13
        }
    }

    private var pillIconSpacing: CGFloat {
        switch sizeClass {
        case .small: return 3
        case .medium: return 4
        case .large: return 5
        }
    }

    private var pillHPadding: CGFloat {
        switch sizeClass {
        case .small: return 7
        case .medium: return 8
        case .large: return 12
        }
    }

    private var pillVPadding: CGFloat {
        switch sizeClass {
        case .small: return 3
        case .medium: return 3
        case .large: return 5
        }
    }

    private var progressHeight: CGFloat {
        switch sizeClass {
        case .small: return 4
        case .medium: return 5
        case .large: return 7
        }
    }

    private var resetFontSize: CGFloat {
        switch sizeClass {
        case .small: return 9
        case .medium: return 10
        case .large: return 12
        }
    }

    private var cardPadding: CGFloat {
        switch sizeClass {
        case .small: return 9
        case .medium: return 9
        case .large: return 14
        }
    }

    private var cardCornerRadius: CGFloat {
        switch sizeClass {
        case .small: return 12
        case .medium: return 14
        case .large: return 18
        }
    }
}
