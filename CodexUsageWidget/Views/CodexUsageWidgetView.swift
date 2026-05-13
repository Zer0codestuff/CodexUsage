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
                SmallWidgetView(snapshot: snapshot, data: data, theme: theme)
            case .systemMedium:
                MediumWidgetView(snapshot: snapshot, data: data, theme: theme)
            default:
                LargeWidgetView(snapshot: snapshot, data: data, theme: theme)
            }
        }
        .containerBackground(theme.widgetBackground, for: .widget)
        .widgetURL(URL(string: "codexusage://refresh"))
    }
}

// MARK: - Small (systemSmall)

private struct SmallWidgetView: View {
    let snapshot: CodexQuotaSnapshot?
    let data: CodexQuotaSnapshot
    let theme: UsageVisualTheme

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 6) {
                PixelBotIcon(size: 18, theme: theme)
                Text(theme.providerTitle)
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(CodexUsageTheme.text.opacity(0.92))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: 0)
                StatusDot(snapshot: snapshot, status: snapshot == nil ? .missingProvider : data.status, theme: theme, diameter: 7)
            }

            QuotaCardView(label: "Current", icon: "bolt.fill", percent: data.sessionPercent, resetAt: data.sessionResetAt, sizeClass: .small, theme: theme)
            QuotaCardView(label: "Weekly", icon: "calendar", percent: data.weeklyPercent, resetAt: data.weeklyResetAt, sizeClass: .small, theme: theme)
        }
    }
}

// MARK: - Medium (systemMedium)

private struct MediumWidgetView: View {
    let snapshot: CodexQuotaSnapshot?
    let data: CodexQuotaSnapshot
    let theme: UsageVisualTheme

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                PixelBotIcon(size: 36, theme: theme)
                VStack(alignment: .leading, spacing: -2) {
                    Text("Usage")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundStyle(CodexUsageTheme.text)
                        .lineLimit(1)
                    Text(theme.providerTitle)
                        .font(.system(size: 12, weight: .regular, design: .rounded))
                        .foregroundStyle(theme.subtext)
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
                LastUpdatedPill(snapshot: snapshot, theme: theme, fontSize: 10)
            }
            .frame(width: 110, alignment: .leading)

            VStack(spacing: 8) {
                QuotaCardView(label: "Current", icon: "bolt.fill", percent: data.sessionPercent, resetAt: data.sessionResetAt, sizeClass: .medium, theme: theme)
                QuotaCardView(label: "Weekly", icon: "calendar", percent: data.weeklyPercent, resetAt: data.weeklyResetAt, sizeClass: .medium, theme: theme)
            }
        }
    }
}

// MARK: - Large (systemLarge)

private struct LargeWidgetView: View {
    let snapshot: CodexQuotaSnapshot?
    let data: CodexQuotaSnapshot
    let theme: UsageVisualTheme

    var body: some View {
        VStack(spacing: 0) {
            HeaderView(
                snapshot: snapshot,
                data: data,
                theme: theme,
                titleSize: 26,
                subtitleSize: 13,
                iconSize: 36
            )

            Spacer(minLength: 10)

            VStack(spacing: 10) {
                QuotaCardView(label: "Current", icon: "bolt.fill", percent: data.sessionPercent, resetAt: data.sessionResetAt, sizeClass: .large, theme: theme)
                QuotaCardView(label: "Weekly", icon: "calendar", percent: data.weeklyPercent, resetAt: data.weeklyResetAt, sizeClass: .large, theme: theme)
            }

            Spacer(minLength: 10)

            FooterStatusView(snapshot: snapshot, status: snapshot == nil ? .missingProvider : data.status, theme: theme, fontSize: 11)
                .frame(maxWidth: .infinity)
        }
    }
}

// MARK: - Header

private struct HeaderView: View {
    let snapshot: CodexQuotaSnapshot?
    let data: CodexQuotaSnapshot
    let theme: UsageVisualTheme
    let titleSize: CGFloat
    let subtitleSize: CGFloat
    let iconSize: CGFloat

    var body: some View {
        HStack(alignment: .center, spacing: iconSize * 0.32) {
            PixelBotIcon(size: iconSize, theme: theme)
            VStack(alignment: .leading, spacing: -1) {
                Text("Usage")
                    .font(.system(size: titleSize, weight: .bold, design: .rounded))
                    .foregroundStyle(CodexUsageTheme.text)
                    .lineLimit(1)
                Text(theme.providerTitle)
                    .font(.system(size: subtitleSize, weight: .regular, design: .rounded))
                    .foregroundStyle(theme.subtext)
                    .lineLimit(1)
            }
            Spacer(minLength: 0)
            LastUpdatedPill(snapshot: snapshot, theme: theme, fontSize: subtitleSize)
        }
    }
}

// MARK: - Status indicator pieces

private struct StatusDot: View {
    let snapshot: CodexQuotaSnapshot?
    let status: QuotaStatus
    let theme: UsageVisualTheme
    let diameter: CGFloat

    var body: some View {
        Circle()
            .fill(color)
            .frame(width: diameter, height: diameter)
            .shadow(color: color.opacity(0.6), radius: diameter * 0.4)
    }

    private var color: Color {
        guard snapshot != nil else { return CodexUsageTheme.subtext }
        switch status {
        case .lowQuota: return CodexUsageTheme.coral
        case .missingProvider, .parseError, .commandError: return CodexUsageTheme.coral
        case .stale: return Color(red: 0.95, green: 0.78, blue: 0.42)
        default: return theme.accent
        }
    }
}

private struct LastUpdatedPill: View {
    let snapshot: CodexQuotaSnapshot?
    let theme: UsageVisualTheme
    let fontSize: CGFloat

    var body: some View {
        HStack(spacing: fontSize * 0.32) {
            Image(systemName: "clock")
                .font(.system(size: fontSize * 0.95, weight: .medium))
                .foregroundStyle(theme.subtext)
            Text(text)
                .font(.system(size: fontSize * 0.95, weight: .medium, design: .rounded))
                .foregroundStyle(theme.subtext)
                .lineLimit(1)
                .fixedSize()
        }
        .padding(.horizontal, fontSize * 0.55)
        .padding(.vertical, fontSize * 0.30)
        .background(
            Capsule().fill(Color.white.opacity(0.06))
                .overlay(Capsule().stroke(Color.white.opacity(0.05), lineWidth: 1))
        )
    }

    private var text: String {
        guard let snapshot else { return "—" }
        let interval = Date().timeIntervalSince(snapshot.lastUpdatedAt)
        if interval < 60 { return "now" }
        let minutes = Int(interval / 60)
        if minutes < 60 { return "\(minutes)m" }
        let hours = minutes / 60
        if hours < 24 { return "\(hours)h" }
        return "\(hours / 24)d"
    }
}
