import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: AIUsageTrackerViewModel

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
                Text("Codex looks for ~/Library/Application Support/AIUsageTracker/codex-quota.py (or .sh / codex-quota), then codex-quota on PATH. Claude Code looks for claude-quota.* in the same places; if none exist it runs ccusage --json when ccusage is installed. Custom runs any shell snippet you save below.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(24)
        .frame(width: 520)
    }
}
