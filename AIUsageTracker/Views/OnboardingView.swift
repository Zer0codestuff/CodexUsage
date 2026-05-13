import SwiftUI

struct OnboardingView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("No quota data yet")
                .font(.headline)
                .foregroundStyle(.white)
            Text("Refresh to read your selected Codex or Claude Code provider, or configure a custom command in Settings.")
                .foregroundStyle(Color(red: 0.60, green: 0.64, blue: 0.78))
        }
        .padding()
        .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 16))
    }
}
