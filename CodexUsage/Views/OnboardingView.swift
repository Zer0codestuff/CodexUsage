import SwiftUI

struct OnboardingView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("No quota data yet")
                .font(.headline)
            Text("Refresh to read ~/.hermes/scripts/codex-quota.py, or configure a custom provider command in Settings.")
                .foregroundStyle(.secondary)
        }
        .padding()
        .background(.quaternary, in: RoundedRectangle(cornerRadius: 16))
    }
}
