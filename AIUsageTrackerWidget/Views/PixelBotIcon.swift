import SwiftUI

struct PixelBotIcon: View {
    let size: CGFloat
    let theme: UsageVisualTheme

    init(size: CGFloat, theme: UsageVisualTheme = .codex) {
        self.size = size
        self.theme = theme
    }

    var body: some View {
        switch theme.kind {
        case .codex: CodexCloudIcon(size: size, theme: theme)
        case .claude: ClaudeMonsterIcon(size: size, theme: theme)
        }
    }
}

// MARK: - Codex (cloud + terminal glyph)

private struct CodexCloudIcon: View {
    let size: CGFloat
    let theme: UsageVisualTheme

    var body: some View {
        ZStack {
            CloudShape()
                .fill(theme.iconGradient)
                .shadow(color: theme.accent.opacity(0.35), radius: size * 0.18, x: 0, y: size * 0.08)
                .overlay(
                    CloudShape()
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
            .foregroundStyle(Color.white)
            .offset(x: -size * 0.02)
        }
        .frame(width: size, height: size)
    }
}

private struct CloudShape: Shape {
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

// MARK: - Claude Code (pixel monster)

private struct ClaudeMonsterIcon: View {
    let size: CGFloat
    let theme: UsageVisualTheme

    /// 9 columns x 8 rows pixel grid.
    /// `#` = body fill, `.` = transparent, `o` = dark eye, `x` = highlight.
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
    private var rows: Int { ClaudeMonsterIcon.bitmap.count }

    var body: some View {
        Canvas { context, canvasSize in
            let pixel = min(canvasSize.width / CGFloat(cols), canvasSize.height / CGFloat(rows))
            let totalWidth = pixel * CGFloat(cols)
            let totalHeight = pixel * CGFloat(rows)
            let originX = (canvasSize.width - totalWidth) / 2
            let originY = (canvasSize.height - totalHeight) / 2

            let glowSize = pixel * 0.30
            context.addFilter(.shadow(color: theme.accent.opacity(0.55), radius: glowSize))

            for (rowIndex, row) in ClaudeMonsterIcon.bitmap.enumerated() {
                for (colIndex, char) in row.enumerated() {
                    let rect = CGRect(
                        x: originX + CGFloat(colIndex) * pixel,
                        y: originY + CGFloat(rowIndex) * pixel,
                        width: pixel,
                        height: pixel
                    )
                    switch char {
                    case "#":
                        context.fill(Path(rect), with: .color(theme.accent))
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
