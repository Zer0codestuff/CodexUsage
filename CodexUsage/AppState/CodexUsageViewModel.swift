import Foundation

@MainActor
final class CodexUsageViewModel: ObservableObject {
    @Published var customProviderCommand: String
    let refresher: CodexQuotaRefresher
    private let resolver: ProviderCommandResolver

    init(resolver: ProviderCommandResolver = ProviderCommandResolver(), refresher: CodexQuotaRefresher = CodexQuotaRefresher()) {
        self.resolver = resolver
        self.refresher = refresher
        self.customProviderCommand = resolver.customProviderCommand()
    }

    func saveCustomProviderCommand() {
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
