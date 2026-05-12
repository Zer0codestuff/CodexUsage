import SwiftUI

struct DashboardView: View {
    @ObservedObject var refresher: CodexQuotaRefresher

    var body: some View {
        let isClaude = refresher.snapshot?.providerName.localizedCaseInsensitiveContains("claude") == true
        let theme = AppTheme.palette(isClaude: isClaude)

        ZStack {
            theme.background.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 22) {
                HStack(spacing: 16) {
                    ProviderIcon(isClaude: isClaude)

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Usage")
                            .font(.system(size: 44, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                        Text(isClaude ? "ClaudeCode" : "Codex")
                            .font(.system(size: 22, weight: .medium, design: .rounded))
                            .foregroundStyle(theme.subtext)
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
                        AppQuotaCard(title: "Current", percent: snapshot.sessionPercent, reset: snapshot.sessionResetAt, theme: theme)
                        AppQuotaCard(title: "Weekly", percent: snapshot.weeklyPercent, reset: snapshot.weeklyResetAt, theme: theme)
                    }

                    HStack(spacing: 8) {
                        Circle()
                            .fill(snapshot.status == .lowQuota ? AppTheme.coral : theme.accent)
                            .frame(width: 8, height: 8)
                            .shadow(color: theme.accent.opacity(0.7), radius: 6)
                        Text(snapshot.status == .lowQuota ? snapshot.status.displayText : "Updated \(snapshot.lastUpdatedAt.formatted(date: .omitted, time: .shortened))")
                            .font(.system(size: 18, weight: .medium, design: .rounded))
                            .foregroundStyle(snapshot.status == .lowQuota ? AppTheme.coral : theme.subtext)
                        Spacer()
                        if !isClaude {
                            Image("CodexPet")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 48, height: 48)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                                .opacity(0.92)
                        }
                        Text("Updated \(snapshot.lastUpdatedAt.formatted(date: .abbreviated, time: .shortened))")
                            .font(.callout)
                            .foregroundStyle(theme.subtext)
                    }
                    .padding(.horizontal, 6)
                } else {
                    OnboardingView()
                }

                if let storageMessage = refresher.storageMessage {
                    Text(storageMessage)
                        .foregroundStyle(theme.subtext)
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
    let theme: AppTheme.Palette

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("\(percent)%")
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Spacer()
                Text(title)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(theme.pillText)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 8)
                    .background(theme.pill.opacity(0.42), in: Capsule())
            }
            AppProgressBar(percent: percent, theme: theme)
            Text("Resets in \(RelativeResetFormatter.string(until: reset))")
                .font(.system(size: 18, weight: .medium, design: .rounded))
                .foregroundStyle(theme.subtext)
        }
        .padding(22)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(LinearGradient(colors: [Color.white.opacity(0.06), theme.card.opacity(0.82)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay(RoundedRectangle(cornerRadius: 22).stroke(Color.white.opacity(0.10), lineWidth: 1))
        )
    }
}

private struct AppProgressBar: View {
    let percent: Int
    let theme: AppTheme.Palette

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.08))
                Capsule()
                    .fill(theme.progressGradient)
                    .frame(width: max(8, proxy.size.width * CGFloat(max(0, min(percent, 100))) / 100))
                    .shadow(color: theme.accent.opacity(0.45), radius: 6)
            }
        }
        .frame(height: 12)
    }
}

private enum AppTheme {
    struct Palette {
        let background: LinearGradient
        let card: Color
        let accent: Color
        let pill: Color
        let subtext: Color
        let pillText: Color
        let progressGradient: LinearGradient
    }

    static let card = Color(red: 0.10, green: 0.12, blue: 0.18)
    static let purple = Color(red: 0.42, green: 0.39, blue: 0.92)
    static let blue = Color(red: 0.55, green: 0.72, blue: 1.00)
    static let violet = Color(red: 0.72, green: 0.48, blue: 1.00)
    static let coral = Color(red: 1.00, green: 0.36, blue: 0.28)
    static let subtext = Color(red: 0.60, green: 0.64, blue: 0.78)
    static let pillText = Color(red: 0.84, green: 0.82, blue: 1.00)
    static let progressGradient = LinearGradient(colors: [violet, blue], startPoint: .leading, endPoint: .trailing)
    static let iconGradient = LinearGradient(colors: [Color(red: 0.35, green: 0.35, blue: 1.00), Color(red: 0.42, green: 0.22, blue: 0.95)], startPoint: .topLeading, endPoint: .bottomTrailing)

    static func palette(isClaude: Bool) -> Palette {
        if isClaude {
            return Palette(
                background: LinearGradient(colors: [Color.black, Color(red: 0.12, green: 0.08, blue: 0.07), Color.black], startPoint: .topLeading, endPoint: .bottomTrailing),
                card: Color(red: 0.12, green: 0.11, blue: 0.10),
                accent: Color(red: 1.00, green: 0.42, blue: 0.30),
                pill: Color(red: 0.44, green: 0.30, blue: 0.42),
                subtext: Color(red: 0.94, green: 0.76, blue: 0.62),
                pillText: Color(red: 1.0, green: 0.86, blue: 0.78),
                progressGradient: LinearGradient(colors: [Color(red: 1.00, green: 0.36, blue: 0.25), Color(red: 0.95, green: 0.72, blue: 0.38)], startPoint: .leading, endPoint: .trailing)
            )
        }
        return Palette(
            background: LinearGradient(colors: [Color(red: 0.01, green: 0.02, blue: 0.06), Color(red: 0.05, green: 0.07, blue: 0.12), Color(red: 0.01, green: 0.02, blue: 0.06)], startPoint: .topLeading, endPoint: .bottomTrailing),
            card: card,
            accent: blue,
            pill: purple,
            subtext: subtext,
            pillText: pillText,
            progressGradient: progressGradient
        )
    }
}

private struct ProviderIcon: View {
    let isClaude: Bool

    var body: some View {
        if isClaude {
            ZStack {
                Circle().fill(Color.black.opacity(0.88))
                Text("C")
                    .font(.system(size: 44, weight: .black, design: .monospaced))
                    .foregroundStyle(Color(red: 1.0, green: 0.42, blue: 0.30))
            }
            .overlay(Circle().stroke(Color(red: 1.0, green: 0.42, blue: 0.30).opacity(0.35), lineWidth: 1))
            .frame(width: 66, height: 66)
        } else {
            Image("CodexLogo")
                .resizable()
                .scaledToFit()
                .frame(width: 66, height: 66)
                .shadow(color: AppTheme.purple.opacity(0.45), radius: 10, x: 0, y: 6)
        }
    }
}
