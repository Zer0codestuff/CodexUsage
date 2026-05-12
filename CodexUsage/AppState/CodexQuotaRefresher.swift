import Foundation
import WidgetKit

@MainActor
final class CodexQuotaRefresher: ObservableObject {
    @Published private(set) var snapshot: CodexQuotaSnapshot?
    @Published private(set) var errorMessage: String?
    @Published private(set) var isRefreshing = false

    private let store: CodexQuotaStore
    private let resolver: ProviderCommandResolver

    init(store: CodexQuotaStore = CodexQuotaStore(), resolver: ProviderCommandResolver = ProviderCommandResolver()) {
        self.store = store
        self.resolver = resolver
        self.snapshot = store.loadSnapshot()
    }

    func refreshNow() async {
        isRefreshing = true
        errorMessage = nil
        defer { isRefreshing = false }

        guard let command = resolver.resolve() else {
            errorMessage = "Provider missing. Expected ~/.hermes/scripts/codex-quota.py or configure a custom command."
            return
        }

        do {
            let provider = ShellQuotaProvider(command: command)
            let newSnapshot = try await provider.fetchQuota()
            try store.saveSnapshot(newSnapshot)
            snapshot = newSnapshot
            WidgetCenter.shared.reloadAllTimelines()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
