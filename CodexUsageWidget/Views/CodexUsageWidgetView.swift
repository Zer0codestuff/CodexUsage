import WidgetKit
import SwiftUI

struct CodexUsageWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let snapshot: CodexQuotaSnapshot?

    var body: some View {
        let data = snapshot ?? .sample
        let theme: UsageVisualTheme = data.providerName.localizedCaseInsensitiveContains("claude") ? .claude : .codex

        Group {
            switch family {
            case .systemSmall:
                SquareWidget(snapshot: snapshot, data: data, theme: theme)
            case .systemMedium:
                RectangularWidget(snapshot: snapshot, data: data, theme: theme)
            default:
                LargeWidget(snapshot: snapshot, data: data, theme: theme)
            }
        }
        .containerBackground(theme.widgetBackground, for: .widget)
        .widgetURL(URL(string: "codexusage://refresh"))
    }
}

private struct WidgetShell<Content: View>: View {
    let padding: CGFloat
    let theme: UsageVisualTheme
    @ViewBuilder let content: Content

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            RoundedRectangle(cornerRadius: 32)
                .stroke(theme.borderGradient, lineWidth: 1.2)
                .padding(1)
            content
                .padding(padding)
        }
    }
}

private struct SquareWidget: View {
    let snapshot: CodexQuotaSnapshot?
    let data: CodexQuotaSnapshot
    let theme: UsageVisualTheme

    var body: some View {
        WidgetShell(padding: 13, theme: theme) {
            VStack(alignment: .leading, spacing: 9) {
                HeaderView(compact: true, theme: theme)
                CompactQuotaBlock(label: "Current", percent: data.sessionPercent, resetAt: data.sessionResetAt, theme: theme)
                CompactQuotaBlock(label: "Weekly", percent: data.weeklyPercent, resetAt: data.weeklyResetAt, theme: theme)
                StatusLine(snapshot: snapshot, status: snapshot == nil ? .missingProvider : data.status, compact: true, theme: theme)
            }
        }
    }
}

private struct RectangularWidget: View {
    let snapshot: CodexQuotaSnapshot?
    let data: CodexQuotaSnapshot
    let theme: UsageVisualTheme

    var body: some View {
        WidgetShell(padding: 14, theme: theme) {
            HStack(spacing: 13) {
                VStack(alignment: .leading, spacing: 10) {
                    HeaderView(compact: true, theme: theme)
                    StatusLine(snapshot: snapshot, status: snapshot == nil ? .missingProvider : data.status, compact: true, theme: theme)
                    Spacer(minLength: 0)
                    if theme.providerTitle == "Codex" {
                        Image("CodexPet")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 52, height: 52)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .opacity(0.92)
                    }
                }
                .frame(width: 112, alignment: .leading)

                VStack(spacing: 10) {
                    QuotaCardView(label: "Current", percent: data.sessionPercent, resetAt: data.sessionResetAt, isCompact: true, theme: theme)
                    QuotaCardView(label: "Weekly", percent: data.weeklyPercent, resetAt: data.weeklyResetAt, isCompact: true, theme: theme)
                }
            }
        }
    }
}

private struct LargeWidget: View {
    let snapshot: CodexQuotaSnapshot?
    let data: CodexQuotaSnapshot
    let theme: UsageVisualTheme

    var body: some View {
        WidgetShell(padding: 28, theme: theme) {
            VStack(alignment: .leading, spacing: 22) {
                HStack(alignment: .center, spacing: 18) {
                    HeaderView(compact: false, theme: theme)
                    Spacer()
                    Image(systemName: "chart.bar.fill")
                        .font(.system(size: 34, weight: .semibold))
                        .foregroundStyle(Color.white.opacity(0.90))
                }

                QuotaCardView(label: "Current", percent: data.sessionPercent, resetAt: data.sessionResetAt, isCompact: false, theme: theme)
                QuotaCardView(label: "Weekly", percent: data.weeklyPercent, resetAt: data.weeklyResetAt, isCompact: false, theme: theme)

                HStack {
                    StatusLine(snapshot: snapshot, status: snapshot == nil ? .missingProvider : data.status, compact: false, theme: theme)
                    Spacer()
                    if theme.providerTitle == "Codex" {
                        Image("CodexPet")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 54, height: 54)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .opacity(0.9)
                    }
                }
            }
        }
    }
}

private struct HeaderView: View {
    let compact: Bool
    let theme: UsageVisualTheme

    var body: some View {
        HStack(spacing: compact ? 9 : 18) {
            PixelBotIcon(isCompact: compact, isClaude: theme.providerTitle == "ClaudeCode")
            VStack(alignment: .leading, spacing: compact ? -1 : 2) {
                Text("Usage")
                    .font(.system(size: compact ? 24 : 42, weight: .bold, design: .rounded))
                    .foregroundStyle(CodexUsageTheme.text)
                    .lineLimit(1)
                Text(theme.providerTitle)
                    .font(.system(size: compact ? 12 : 24, weight: .medium, design: .rounded))
                    .foregroundStyle(theme.subtext)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
            if compact {
                Image(systemName: "chart.bar.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Color.white.opacity(0.84))
            }
        }
    }
}

private struct CompactQuotaBlock: View {
    let label: String
    let percent: Int
    let resetAt: Date?
    let theme: UsageVisualTheme

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .firstTextBaseline) {
                Text("\(percent)%")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundStyle(CodexUsageTheme.text)
                Spacer(minLength: 4)
                Text(label)
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .foregroundStyle(CodexUsageTheme.pillText)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Capsule().fill(theme.pill.opacity(0.45)))
            }
            QuotaProgressBar(percent: percent, isCompact: true, theme: theme)
            Text(RelativeResetFormatter.string(until: resetAt))
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundStyle(theme.subtext)
                .lineLimit(1)
        }
        .padding(8)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white.opacity(0.055))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(CodexUsageTheme.cardBorder, lineWidth: 1))
        )
    }
}

private struct StatusLine: View {
    let snapshot: CodexQuotaSnapshot?
    let status: QuotaStatus
    let compact: Bool
    let theme: UsageVisualTheme

    var body: some View {
        HStack(spacing: compact ? 5 : 8) {
            Circle()
                .fill(status == .lowQuota ? CodexUsageTheme.coral : theme.accent)
                .frame(width: compact ? 5 : 7, height: compact ? 5 : 7)
            Text(text)
                .font(.system(size: compact ? 10 : 17, weight: .medium, design: .rounded))
                .foregroundStyle(status == .lowQuota ? CodexUsageTheme.coral : theme.subtext)
                .lineLimit(1)
        }
    }

    private var text: String {
        guard let snapshot else { return "No data" }
        switch status {
        case .lowQuota:
            return "Low quota"
        case .missingProvider:
            return "Provider missing"
        case .parseError:
            return "Parse error"
        case .commandError:
            return "Command error"
        default:
            return "Updated \(snapshot.lastUpdatedAt.formatted(date: .omitted, time: .shortened))"
        }
    }
}
