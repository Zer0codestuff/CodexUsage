import SwiftUI

struct DashboardView: View {
    @ObservedObject var refresher: CodexQuotaRefresher

    var body: some View {
        let isClaude = refresher.snapshot?.providerName.localizedCaseInsensitiveContains("claude") == true
        let theme = DashboardTheme.palette(isClaude: isClaude)

        ZStack {
            Color.black.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 22) {
                DashboardHeader(theme: theme, isRefreshing: refresher.isRefreshing) {
                    Task { await refresher.refreshNow() }
                }

                if let snapshot = refresher.snapshot {
                    Spacer(minLength: 0)
                    VStack(spacing: 16) {
                        DashboardQuotaCard(
                            title: "Current",
                            icon: "bolt.fill",
                            percent: snapshot.sessionPercent,
                            reset: snapshot.sessionResetAt,
                            gradient: theme.currentGradient,
                            accent: theme.accent,
                            theme: theme
                        )
                        DashboardQuotaCard(
                            title: "Weekly",
                            icon: "calendar",
                            percent: snapshot.weeklyPercent,
                            reset: snapshot.weeklyResetAt,
                            gradient: theme.weeklyGradient,
                            accent: theme.secondaryAccent,
                            theme: theme
                        )
                    }
                    Spacer(minLength: 0)

                    DashboardFooter(snapshot: snapshot, theme: theme)
                } else {
                    OnboardingView()
                    Spacer(minLength: 0)
                }

                if let storageMessage = refresher.storageMessage {
                    Text(storageMessage)
                        .foregroundStyle(theme.subtext)
                        .font(.callout)
                }

                if let error = refresher.errorMessage {
                    Text(error)
                        .foregroundStyle(DashboardTheme.coral)
                        .font(.callout)
                }
            }
            .padding(28)
        }
        .frame(minWidth: 620, minHeight: 560)
        .task { if refresher.snapshot == nil { await refresher.refreshNow() } }
    }
}

// MARK: - Header

private struct DashboardHeader: View {
    let theme: DashboardTheme.Palette
    let isRefreshing: Bool
    let onRefresh: () -> Void

    var body: some View {
        HStack(spacing: 16) {
            DashboardProviderIcon(theme: theme, size: 56)

            VStack(alignment: .leading, spacing: 0) {
                Text("Usage")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text(theme.providerTitle)
                    .font(.system(size: 16, weight: .regular, design: .rounded))
                    .foregroundStyle(theme.subtext)
            }

            Spacer()

            Button {
                onRefresh()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: isRefreshing ? "ellipsis" : "arrow.clockwise")
                        .font(.system(size: 13, weight: .semibold))
                    Text(isRefreshing ? "Refreshing" : "Refresh")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(
                    Capsule()
                        .fill(theme.pill.opacity(0.55))
                        .overlay(Capsule().stroke(theme.accent.opacity(0.18), lineWidth: 1))
                )
                .foregroundStyle(theme.pillText)
            }
            .buttonStyle(.plain)
            .disabled(isRefreshing)
        }
    }
}

// MARK: - Quota Card

private struct DashboardQuotaCard: View {
    let title: String
    let icon: String
    let percent: Int
    let reset: Date?
    let gradient: LinearGradient
    let accent: Color
    let theme: DashboardTheme.Palette

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Text("\(percent)%")
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                Spacer(minLength: 8)
                HStack(spacing: 6) {
                    Image(systemName: icon)
                        .font(.system(size: 12, weight: .semibold))
                    Text(title)
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                }
                .foregroundStyle(theme.pillText)
                .fixedSize()
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(theme.pill.opacity(0.55))
                        .overlay(Capsule().stroke(theme.accent.opacity(0.18), lineWidth: 1))
                )
            }
            DashboardProgressBar(percent: percent, gradient: gradient, accent: accent, trackColor: theme.progressTrack)
            HStack(spacing: 6) {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(theme.subtext.opacity(0.85))
                Text(RelativeResetFormatter.string(until: reset))
                    .font(.system(size: 14, weight: .regular, design: .rounded))
                    .foregroundStyle(theme.subtext)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.05), Color.white.opacity(0.02)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(Color.white.opacity(0.06), lineWidth: 1)
                )
        )
    }
}

// MARK: - Progress Bar

private struct DashboardProgressBar: View {
    let percent: Int
    let gradient: LinearGradient
    let accent: Color
    let trackColor: Color

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(trackColor)
                Capsule()
                    .fill(gradient)
                    .frame(width: max(8, proxy.size.width * CGFloat(max(0, min(percent, 100))) / 100))
                    .shadow(color: accent.opacity(0.35), radius: 5)
            }
        }
        .frame(height: 8)
    }
}

// MARK: - Footer

private struct DashboardFooter: View {
    let snapshot: CodexQuotaSnapshot
    let theme: DashboardTheme.Palette

    var body: some View {
        HStack(spacing: 8) {
            leadingMark
            Text(footerText)
                .font(footerFont)
                .foregroundStyle(textColor)
            Spacer()
            HStack(spacing: 6) {
                Image(systemName: "clock")
                    .font(.system(size: 11, weight: .medium))
                Text("Updated \(snapshot.lastUpdatedAt.formatted(date: .abbreviated, time: .shortened))")
                    .font(.system(size: 12, weight: .regular, design: .rounded))
            }
            .foregroundStyle(theme.subtext.opacity(0.85))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            Capsule()
                .fill(Color.white.opacity(0.04))
                .overlay(Capsule().stroke(Color.white.opacity(0.05), lineWidth: 1))
        )
    }

    @ViewBuilder
    private var leadingMark: some View {
        if theme.isClaude {
            Text("✦")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(dotColor)
        } else {
            Circle()
                .fill(dotColor)
                .frame(width: 8, height: 8)
                .shadow(color: dotColor.opacity(0.6), radius: 4)
        }
    }

    private var footerFont: Font {
        theme.isClaude
            ? .system(size: 14, weight: .regular, design: .monospaced)
            : .system(size: 14, weight: .medium, design: .rounded)
    }

    private var dotColor: Color {
        switch snapshot.status {
        case .lowQuota, .missingProvider, .parseError, .commandError: return DashboardTheme.coral
        case .stale: return Color(red: 0.95, green: 0.78, blue: 0.42)
        default: return theme.accent
        }
    }

    private var textColor: Color {
        switch snapshot.status {
        case .lowQuota, .missingProvider, .parseError, .commandError: return DashboardTheme.coral
        default:
            return theme.isClaude ? theme.accent.opacity(0.95) : .white.opacity(0.85)
        }
    }

    private var footerText: String {
        switch snapshot.status {
        case .lowQuota: return "Low quota"
        case .musing: return "Musing..."
        case .stale: return "Stale data"
        case .missingProvider: return "Provider missing"
        case .parseError: return "Parse error"
        case .commandError: return "Command error"
        default: return theme.isClaude ? "Musing..." : "Live"
        }
    }
}

// MARK: - Provider Icon

private struct DashboardProviderIcon: View {
    let theme: DashboardTheme.Palette
    let size: CGFloat

    var body: some View {
        if theme.isClaude {
            DashboardClaudeMonster(size: size, accent: theme.accent)
        } else {
            DashboardCodexCloud(size: size, theme: theme)
        }
    }
}

private struct DashboardCodexCloud: View {
    let size: CGFloat
    let theme: DashboardTheme.Palette

    var body: some View {
        ZStack {
            DashboardCloudShape()
                .fill(theme.iconGradient)
                .shadow(color: theme.accent.opacity(0.35), radius: size * 0.18, x: 0, y: size * 0.08)
                .overlay(
                    DashboardCloudShape()
                        .stroke(Color.white.opacity(0.18), lineWidth: max(0.5, size * 0.02))
                )

            HStack(spacing: size * 0.06) {
                Image(systemName: "chevron.right")
                    .font(.system(size: size * 0.34, weight: .bold, design: .rounded))
                Rectangle()
                    .fill(Color.white)
                    .frame(width: size * 0.20, height: size * 0.06)
                    .cornerRadius(size * 0.02)
                    .offset(y: size * 0.10)
            }
            .foregroundStyle(.white)
            .offset(x: -size * 0.02)
        }
        .frame(width: size, height: size)
    }
}

private struct DashboardClaudeMonster: View {
    let size: CGFloat
    let accent: Color

    private static let bitmap: [String] = [
        ".#.....#.",
        ".#.....#.",
        ".#######.",
        "#########",
        "#.o#.#o.#",
        "#########",
        ".#######.",
        "#.#...#.#",
    ]

    private var cols: Int { 9 }
    private var rows: Int { DashboardClaudeMonster.bitmap.count }

    var body: some View {
        Canvas { context, canvasSize in
            let pixel = min(canvasSize.width / CGFloat(cols), canvasSize.height / CGFloat(rows))
            let totalWidth = pixel * CGFloat(cols)
            let totalHeight = pixel * CGFloat(rows)
            let originX = (canvasSize.width - totalWidth) / 2
            let originY = (canvasSize.height - totalHeight) / 2
            context.addFilter(.shadow(color: accent.opacity(0.55), radius: pixel * 0.3))

            for (rowIndex, row) in DashboardClaudeMonster.bitmap.enumerated() {
                for (colIndex, char) in row.enumerated() {
                    let rect = CGRect(
                        x: originX + CGFloat(colIndex) * pixel,
                        y: originY + CGFloat(rowIndex) * pixel,
                        width: pixel,
                        height: pixel
                    )
                    switch char {
                    case "#":
                        context.fill(Path(rect), with: .color(accent))
                    case "o":
                        context.fill(Path(rect), with: .color(.black.opacity(0.85)))
                    default:
                        break
                    }
                }
            }
        }
        .frame(width: size, height: size)
    }
}

private struct DashboardCloudShape: Shape {
    func path(in rect: CGRect) -> Path {
        let cx = rect.midX
        let cy = rect.midY
        let r = min(rect.width, rect.height) * 0.5
        var path = Path()
        let lobes = 8
        let outer = r * 0.98
        let inner = r * 0.80
        for i in 0..<(lobes * 2) {
            let angle = (Double(i) / Double(lobes * 2)) * .pi * 2 - .pi / 2
            let radius = i % 2 == 0 ? outer : inner
            let x = cx + CGFloat(cos(angle)) * radius
            let y = cy + CGFloat(sin(angle)) * radius
            if i == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                let prevAngle = (Double(i - 1) / Double(lobes * 2)) * .pi * 2 - .pi / 2
                let midAngle = (angle + prevAngle) / 2
                let controlRadius = (radius + (i % 2 == 0 ? inner : outer)) / 2 * 1.05
                let ctrl = CGPoint(
                    x: cx + CGFloat(cos(midAngle)) * controlRadius,
                    y: cy + CGFloat(sin(midAngle)) * controlRadius
                )
                path.addQuadCurve(to: CGPoint(x: x, y: y), control: ctrl)
            }
        }
        path.closeSubpath()
        return path
    }
}

// MARK: - Theme

private enum DashboardTheme {
    struct Palette {
        let isClaude: Bool
        let providerTitle: String
        let card: Color
        let accent: Color
        let secondaryAccent: Color
        let pill: Color
        let pillText: Color
        let subtext: Color
        let progressTrack: Color
        let currentGradient: LinearGradient
        let weeklyGradient: LinearGradient
        let iconGradient: LinearGradient
    }

    static let coral = Color(red: 1.00, green: 0.40, blue: 0.32)

    static func palette(isClaude: Bool) -> Palette {
        if isClaude {
            return Palette(
                isClaude: true,
                providerTitle: "ClaudeCode",
                card: Color(white: 0.10).opacity(0.55),
                accent: Color(red: 1.00, green: 0.42, blue: 0.28),
                secondaryAccent: Color(red: 0.78, green: 0.90, blue: 0.40),
                pill: Color(red: 0.30, green: 0.20, blue: 0.30),
                pillText: Color(red: 0.96, green: 0.86, blue: 0.84),
                subtext: Color(red: 0.74, green: 0.62, blue: 0.58),
                progressTrack: Color(red: 0.20, green: 0.13, blue: 0.18).opacity(0.85),
                currentGradient: LinearGradient(
                    colors: [Color(red: 1.00, green: 0.36, blue: 0.20), Color(red: 1.00, green: 0.52, blue: 0.30)],
                    startPoint: .leading,
                    endPoint: .trailing
                ),
                weeklyGradient: LinearGradient(
                    colors: [Color(red: 0.72, green: 0.88, blue: 0.34), Color(red: 0.86, green: 0.95, blue: 0.45)],
                    startPoint: .leading,
                    endPoint: .trailing
                ),
                iconGradient: LinearGradient(
                    colors: [Color(red: 1.00, green: 0.46, blue: 0.32), Color(red: 1.00, green: 0.36, blue: 0.20)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        }
        let codexGradient = LinearGradient(
            colors: [Color(red: 0.78, green: 0.70, blue: 1.00), Color(red: 0.58, green: 0.74, blue: 1.00)],
            startPoint: .leading,
            endPoint: .trailing
        )
        return Palette(
            isClaude: false,
            providerTitle: "Codex",
            card: Color(white: 0.10).opacity(0.55),
            accent: Color(red: 0.62, green: 0.62, blue: 1.00),
            secondaryAccent: Color(red: 0.78, green: 0.70, blue: 1.00),
            pill: Color(red: 0.30, green: 0.27, blue: 0.55),
            pillText: Color(red: 0.86, green: 0.84, blue: 1.00),
            subtext: Color(red: 0.62, green: 0.62, blue: 0.70),
            progressTrack: Color.white.opacity(0.08),
            currentGradient: codexGradient,
            weeklyGradient: codexGradient,
            iconGradient: LinearGradient(
                colors: [Color(red: 0.62, green: 0.55, blue: 1.00), Color(red: 0.48, green: 0.62, blue: 1.00)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
    }
}
