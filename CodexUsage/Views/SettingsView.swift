import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: CodexUsageViewModel

    var body: some View {
        Form {
            Section("Provider") {
                Picker("Usage provider", selection: $viewModel.selectedProviderKind) {
                    ForEach(UsageProviderKind.allCases, id: \.self) { kind in
                        Text(kind.displayName).tag(kind)
                    }
                }
                .pickerStyle(.segmented)
                .onChange(of: viewModel.selectedProviderKind) {
                    viewModel.saveProviderSelection()
                }

                TextField("Custom provider command", text: $viewModel.customProviderCommand)
                Button("Save Provider Command") {
                    viewModel.saveCustomProviderCommand()
                }
                Text("Codex uses ~/.hermes/scripts/codex-quota.py. Claude Code uses ~/.hermes/scripts/claude-quota.py when present, or ccusage --json if available. Custom commands should output the documented quota format.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(24)
        .frame(width: 520)
    }
}
