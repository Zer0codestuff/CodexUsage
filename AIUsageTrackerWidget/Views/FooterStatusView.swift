import SwiftUI

struct FooterStatusView: View {
    let snapshot: CodexQuotaSnapshot?
    let status: QuotaStatus
    let theme: UsageVisualTheme
    let fontSize: CGFloat

    init(snapshot: CodexQuotaSnapshot?, status: QuotaStatus, theme: UsageVisualTheme = .codex, fontSize: CGFloat = 12) {
        self.snapshot = snapshot
        self.status = status
        self.theme = theme
        self.fontSize = fontSize
    }

    var body: some View {
        HStack(spacing: fontSize * 0.5) {
            leadingMark
            Text(displayText)
                .font(font)
                .foregroundStyle(textColor)
                .lineLimit(1)
        }
        .padding(.horizontal, fontSize * 0.9)
        .padding(.vertical, fontSize * 0.45)
        .background(
            Capsule()
                .fill(Color.white.opacity(0.05))
                .overlay(Capsule().stroke(Color.white.opacity(0.05), lineWidth: 1))
        )
    }

    @ViewBuilder
    private var leadingMark: some View {
        switch theme.kind {
        case .claude:
            // Asterisk for the Claude variant (matches mockup "* Musing...").
            Text("✦")
                .font(.system(size: fontSize * 1.05, weight: .bold))
                .foregroundStyle(dotColor)
        case .codex:
            Circle()
                .fill(dotColor)
                .frame(width: fontSize * 0.55, height: fontSize * 0.55)
                .shadow(color: dotColor.opacity(0.6), radius: fontSize * 0.35)
        }
    }

    private var font: Font {
        switch theme.kind {
        case .claude: return .system(size: fontSize, weight: .regular, design: .monospaced)
        case .codex: return .system(size: fontSize, weight: .medium, design: .rounded)
        }
    }

    private var dotColor: Color {
        switch status {
        case .lowQuota, .missingProvider, .parseError, .commandError: return AIUsageTrackerTheme.coral
        case .stale: return Color(red: 0.95, green: 0.78, blue: 0.42)
        default: return theme.accent
        }
    }

    private var textColor: Color {
        switch status {
        case .lowQuota, .missingProvider, .parseError, .commandError: return AIUsageTrackerTheme.coral
        default:
            return theme.kind == .claude ? theme.accent.opacity(0.95) : Color.white.opacity(0.85)
        }
    }

    private var displayText: String {
        guard let snapshot else { return "No data yet" }
        switch status {
        case .lowQuota: return "Low quota"
        case .stale: return "Stale data"
        case .missingProvider: return "Provider missing"
        case .parseError: return "Parse error"
        case .commandError: return "Command error"
        case .musing: return "Musing..."
        default:
            if theme.kind == .claude {
                return "Musing..."
            }
            return "Updated \(snapshot.lastUpdatedAt.formatted(date: .omitted, time: .shortened))"
        }
    }
}
