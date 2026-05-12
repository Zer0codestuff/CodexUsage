import SwiftUI

struct FooterStatusView: View {
    let status: QuotaStatus

    var body: some View {
        Text("* \(status.displayText)")
            .font(.system(size: 11, weight: .semibold, design: .monospaced))
            .foregroundStyle(status == .lowQuota ? CodexUsageTheme.coral : CodexUsageTheme.subtext)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
