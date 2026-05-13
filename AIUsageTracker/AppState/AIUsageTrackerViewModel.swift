import Foundation

@MainActor
final class AIUsageTrackerViewModel: ObservableObject {
    @Published var customProviderCommand: String
    @Published var selectedProviderKind: UsageProviderKind
    let refresher: CodexQuotaRefresher
    private let resolver: ProviderCommandResolver

    init(resolver: ProviderCommandResolver = ProviderCommandResolver(), refresher: CodexQuotaRefresher? = nil) {
        self.resolver = resolver
        self.refresher = refresher ?? CodexQuotaRefresher(resolver: resolver)
        self.customProviderCommand = resolver.customProviderCommand()
        self.selectedProviderKind = resolver.selectedProviderKind()
    }

    func saveProviderSelection() {
        resolver.setSelectedProviderKind(selectedProviderKind)
        Task {
            await refresher.persistThemeSelection(selectedProviderKind)
            await refresher.refreshNow()
        }
    }

    func saveCustomProviderCommand() {
        resolver.setCustomProviderCommand(customProviderCommand.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : customProviderCommand)
        saveProviderSelection()
    }

    func startPeriodicRefresh() {
        refresher.startPeriodicRefresh()
    }

    func handleOpenURL(_ url: URL) async {
        guard url.scheme == "aiusagetracker" else { return }
        await refresher.refreshNow()
    }
}
