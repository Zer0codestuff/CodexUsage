import SwiftUI

struct PixelBotIcon: View {
    var body: some View {
        VStack(spacing: 2) {
            HStack(spacing: 2) {
                pixel(CodexUsageTheme.coral)
                pixel(CodexUsageTheme.orange)
                pixel(CodexUsageTheme.coral)
            }
            HStack(spacing: 2) {
                pixel(CodexUsageTheme.purple)
                pixel(CodexUsageTheme.lime)
                pixel(CodexUsageTheme.purple)
            }
            HStack(spacing: 2) {
                pixel(CodexUsageTheme.orange)
                pixel(CodexUsageTheme.coral)
                pixel(CodexUsageTheme.orange)
            }
        }
        .padding(4)
        .background(RoundedRectangle(cornerRadius: 6).fill(Color.white.opacity(0.08)))
    }

    private func pixel(_ color: Color) -> some View {
        Rectangle().fill(color).frame(width: 5, height: 5)
    }
}
