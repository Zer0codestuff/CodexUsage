import SwiftUI

struct PixelBotIcon: View {
    let isCompact: Bool
    let isClaude: Bool

    init(isCompact: Bool, isClaude: Bool = false) {
        self.isCompact = isCompact
        self.isClaude = isClaude
    }

    var body: some View {
        if isClaude {
            ClaudePixelIcon(isCompact: isCompact)
        } else {
            Image("CodexLogo")
                .resizable()
                .scaledToFit()
                .frame(width: isCompact ? 36 : 66, height: isCompact ? 36 : 66)
                .shadow(color: CodexUsageTheme.purple.opacity(0.45), radius: 10, x: 0, y: 6)
        }
    }
}

private struct ClaudePixelIcon: View {
    let isCompact: Bool

    var body: some View {
        ZStack {
            Circle()
                .fill(Color.black.opacity(0.88))
            Text("C")
                .font(.system(size: isCompact ? 24 : 44, weight: .black, design: .monospaced))
                .foregroundStyle(Color(red: 1.0, green: 0.42, blue: 0.30))
                .shadow(color: Color(red: 1.0, green: 0.42, blue: 0.30).opacity(0.55), radius: 2, x: 1, y: 1)
        }
        .overlay(Circle().stroke(Color(red: 1.0, green: 0.42, blue: 0.30).opacity(0.35), lineWidth: 1))
        .frame(width: isCompact ? 36 : 66, height: isCompact ? 36 : 66)
    }
}
