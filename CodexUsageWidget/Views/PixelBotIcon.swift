import SwiftUI

struct PixelBotIcon: View {
    let isCompact: Bool

    var body: some View {
        Image("CodexLogo")
            .resizable()
            .scaledToFit()
            .frame(width: isCompact ? 36 : 66, height: isCompact ? 36 : 66)
            .shadow(color: CodexUsageTheme.purple.opacity(0.45), radius: 10, x: 0, y: 6)
    }
}
