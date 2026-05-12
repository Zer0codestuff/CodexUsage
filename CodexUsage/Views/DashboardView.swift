import SwiftUI

struct DashboardView: View {
    @ObservedObject var refresher: CodexQuotaRefresher

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Codex Usage")
                .font(.largeTitle.bold())

            if let snapshot = refresher.snapshot {
                HStack(spacing: 14) {
                    AppQuotaCard(title: "Current", percent: snapshot.sessionPercent, reset: snapshot.sessionResetAt, color: .orange)
                    AppQuotaCard(title: "Weekly", percent: snapshot.weeklyPercent, reset: snapshot.weeklyResetAt, color: .green)
                }
                Text("* \(snapshot.status.displayText)")
                    .font(.system(.body, design: .monospaced))
                    .foregroundStyle(.secondary)
                Text("Last updated: \(snapshot.lastUpdatedAt.formatted(date: .abbreviated, time: .shortened))")
                    .foregroundStyle(.secondary)
            } else {
                OnboardingView()
            }

            if let error = refresher.errorMessage {
                Text(error)
                    .foregroundStyle(.red)
                    .font(.callout)
            }

            Button(refresher.isRefreshing ? "Refreshing…" : "Refresh Now") {
                Task { await refresher.refreshNow() }
            }
            .disabled(refresher.isRefreshing)
        }
        .padding(24)
        .frame(minWidth: 520, minHeight: 360)
        .task { if refresher.snapshot == nil { await refresher.refreshNow() } }
    }
}

private struct AppQuotaCard: View {
    let title: String
    let percent: Int
    let reset: Date?
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("\(percent)%").font(.title.bold())
                Spacer()
                Text(title).font(.caption.bold()).padding(.horizontal, 8).padding(.vertical, 4).background(.purple.opacity(0.25), in: Capsule())
            }
            ProgressView(value: Double(percent), total: 100)
                .tint(color)
            Text("Resets in \(RelativeResetFormatter.string(until: reset))")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(.quaternary, in: RoundedRectangle(cornerRadius: 16))
    }
}
