import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: CodexUsageViewModel

    var body: some View {
        Form {
            Section("Provider") {
                TextField("Custom provider command", text: $viewModel.customProviderCommand)
                Button("Save Provider Command") {
                    viewModel.saveCustomProviderCommand()
                }
                Text("Leave empty to auto-discover ~/.hermes/scripts/codex-quota.py for the current user.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(24)
        .frame(width: 520)
    }
}
