import SwiftUI

struct FooterStatusView: View {
    let snapshot: CodexQuotaSnapshot?
    let status: QuotaStatus
    let isCompact: Bool

    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(status == .lowQuota ? CodexUsageTheme.coral : CodexUsageTheme.blue)
                .frame(width: isCompact ? 5 : 7, height: isCompact ? 5 : 7)
                .shadow(color: status == .lowQuota ? CodexUsageTheme.coral.opacity(0.7) : CodexUsageTheme.blue.opacity(0.8), radius: 5)
            Text(displayText)
                .font(.system(size: isCompact ? 12 : 18, weight: .medium, design: .rounded))
                .foregroundStyle(status == .lowQuota ? CodexUsageTheme.coral : CodexUsageTheme.subtext)
        }
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var displayText: String {
        guard let snapshot else { return "No data yet" }
        switch status {
        case .lowQuota:
            return "Low quota"
        case .stale:
            return "Stale data"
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
