import SwiftUI

struct DashboardView: View {
    @ObservedObject var refresher: CodexQuotaRefresher

    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 22) {
                HStack(spacing: 16) {
                    Image("CodexLogo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 66, height: 66)
                        .shadow(color: AppTheme.purple.opacity(0.45), radius: 10, x: 0, y: 6)

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Usage")
                            .font(.system(size: 44, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                        Text("Codex")
                            .font(.system(size: 22, weight: .medium, design: .rounded))
                            .foregroundStyle(AppTheme.subtext)
                    }

                    Spacer()

                    Button {
                        Task { await refresher.refreshNow() }
                    } label: {
                        Label(refresher.isRefreshing ? "Refreshing..." : "Refresh", systemImage: "arrow.clockwise")
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(refresher.isRefreshing)
                }

                if let snapshot = refresher.snapshot {
                    VStack(spacing: 16) {
                        AppQuotaCard(title: "Current", percent: snapshot.sessionPercent, reset: snapshot.sessionResetAt)
                        AppQuotaCard(title: "Weekly", percent: snapshot.weeklyPercent, reset: snapshot.weeklyResetAt)
                    }

                    HStack(spacing: 8) {
                        Circle()
                            .fill(snapshot.status == .lowQuota ? AppTheme.coral : AppTheme.blue)
                            .frame(width: 8, height: 8)
                            .shadow(color: AppTheme.blue.opacity(0.7), radius: 6)
                        Text(snapshot.status == .lowQuota ? snapshot.status.displayText : "Updated \(snapshot.lastUpdatedAt.formatted(date: .omitted, time: .shortened))")
                            .font(.system(size: 18, weight: .medium, design: .rounded))
                            .foregroundStyle(snapshot.status == .lowQuota ? AppTheme.coral : AppTheme.subtext)
                        Spacer()
                        Image("CodexPet")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 48, height: 48)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                            .opacity(0.92)
                        Text("Updated \(snapshot.lastUpdatedAt.formatted(date: .abbreviated, time: .shortened))")
                            .font(.callout)
                            .foregroundStyle(AppTheme.subtext)
                    }
                    .padding(.horizontal, 6)
                } else {
                    OnboardingView()
                }

                if let storageMessage = refresher.storageMessage {
                    Text(storageMessage)
                        .foregroundStyle(AppTheme.subtext)
                        .font(.callout)
                }

                if let error = refresher.errorMessage {
                    Text(error)
                        .foregroundStyle(AppTheme.coral)
                        .font(.callout)
                }
            }
            .padding(28)
        }
        .frame(minWidth: 620, minHeight: 560)
        .task { if refresher.snapshot == nil { await refresher.refreshNow() } }
    }
}

private struct AppQuotaCard: View {
    let title: String
    let percent: Int
    let reset: Date?

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("\(percent)%")
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Spacer()
                Text(title)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.pillText)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 8)
                    .background(AppTheme.purple.opacity(0.34), in: Capsule())
            }
            AppProgressBar(percent: percent)
            Text("Resets in \(RelativeResetFormatter.string(until: reset))")
                .font(.system(size: 18, weight: .medium, design: .rounded))
                .foregroundStyle(AppTheme.subtext)
        }
        .padding(22)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(LinearGradient(colors: [Color.white.opacity(0.06), AppTheme.card.opacity(0.82)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay(RoundedRectangle(cornerRadius: 22).stroke(Color.white.opacity(0.10), lineWidth: 1))
        )
    }
}

private struct AppProgressBar: View {
    let percent: Int

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.08))
                Capsule()
                    .fill(AppTheme.progressGradient)
                    .frame(width: max(8, proxy.size.width * CGFloat(max(0, min(percent, 100))) / 100))
                    .shadow(color: AppTheme.blue.opacity(0.45), radius: 6)
            }
        }
        .frame(height: 12)
    }
}

private enum AppTheme {
    static let background = LinearGradient(
        colors: [Color(red: 0.01, green: 0.02, blue: 0.06), Color(red: 0.05, green: 0.07, blue: 0.12), Color(red: 0.01, green: 0.02, blue: 0.06)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    static let card = Color(red: 0.10, green: 0.12, blue: 0.18)
    static let purple = Color(red: 0.42, green: 0.39, blue: 0.92)
    static let blue = Color(red: 0.55, green: 0.72, blue: 1.00)
    static let violet = Color(red: 0.72, green: 0.48, blue: 1.00)
    static let coral = Color(red: 1.00, green: 0.36, blue: 0.28)
    static let subtext = Color(red: 0.60, green: 0.64, blue: 0.78)
    static let pillText = Color(red: 0.84, green: 0.82, blue: 1.00)
    static let progressGradient = LinearGradient(colors: [violet, blue], startPoint: .leading, endPoint: .trailing)
    static let iconGradient = LinearGradient(colors: [Color(red: 0.35, green: 0.35, blue: 1.00), Color(red: 0.42, green: 0.22, blue: 0.95)], startPoint: .topLeading, endPoint: .bottomTrailing)
}
