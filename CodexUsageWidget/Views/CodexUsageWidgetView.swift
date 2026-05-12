import WidgetKit
import SwiftUI

struct CodexUsageWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let snapshot: CodexQuotaSnapshot?

    var body: some View {
        let data = snapshot ?? .sample
        VStack(alignment: .leading, spacing: family == .systemSmall ? 6 : 8) {
            header
            QuotaCardView(label: "Current", percent: data.sessionPercent, resetAt: data.sessionResetAt, accent: data.sessionPercent < 15 ? CodexUsageTheme.coral : CodexUsageTheme.orange)
            QuotaCardView(label: "Weekly", percent: data.weeklyPercent, resetAt: data.weeklyResetAt, accent: data.weeklyPercent < 20 ? CodexUsageTheme.coral : CodexUsageTheme.lime)
            FooterStatusView(status: snapshot == nil ? .missingProvider : data.status)
        }
        .padding(10)
        .containerBackground(CodexUsageTheme.background, for: .widget)
        .widgetURL(URL(string: "codexusage://refresh"))
    }

    private var header: some View {
        HStack(spacing: 8) {
            PixelBotIcon()
            Text("Usage")
                .font(.system(.headline, design: .serif).weight(.bold))
                .foregroundStyle(CodexUsageTheme.text)
            Spacer()
            Image(systemName: "battery.75percent")
                .foregroundStyle(CodexUsageTheme.lime)
                .font(.caption.bold())
        }
    }
}
