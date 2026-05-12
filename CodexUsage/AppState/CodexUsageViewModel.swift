import Foundation

@MainActor
final class CodexUsageViewModel: ObservableObject {
    @Published var customProviderCommand: String
    @Published var selectedProviderKind: UsageProviderKind
    let refresher: CodexQuotaRefresher
    private let resolver: ProviderCommandResolver

    init(resolver: ProviderCommandResolver = ProviderCommandResolver(), refresher: CodexQuotaRefresher = CodexQuotaRefresher()) {
        self.resolver = resolver
        self.refresher = refresher
        self.customProviderCommand = resolver.customProviderCommand()
        self.selectedProviderKind = resolver.selectedProviderKind()
    }

    func saveProviderSelection() {
        resolver.setSelectedProviderKind(selectedProviderKind)
    }

    func saveCustomProviderCommand() {
        saveProviderSelection()
        resolver.setCustomProviderCommand(customProviderCommand.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : customProviderCommand)
    }

    func startPeriodicRefresh() {
        refresher.startPeriodicRefresh()
    }

    func handleOpenURL(_ url: URL) async {
        guard url.scheme == "codexusage" else { return }
        await refresher.refreshNow()
    }
}
