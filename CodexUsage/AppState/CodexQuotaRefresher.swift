import Foundation
import WidgetKit

@MainActor
final class CodexQuotaRefresher: ObservableObject {
    @Published private(set) var snapshot: CodexQuotaSnapshot?
    @Published private(set) var errorMessage: String?
    @Published private(set) var storageMessage: String?
    @Published private(set) var isRefreshing = false

    private let store: CodexQuotaStore
    private let resolver: ProviderCommandResolver
    private var periodicRefreshTask: Task<Void, Never>?

    init(store: CodexQuotaStore = CodexQuotaStore(), resolver: ProviderCommandResolver = ProviderCommandResolver()) {
        self.store = store
        self.resolver = resolver
        self.snapshot = store.loadSnapshot()
        self.storageMessage = store.isAppGroupAvailable ? nil : "App Group unavailable; using local development fallback storage."
    }

    deinit {
        periodicRefreshTask?.cancel()
    }

    func refreshNow() async {
        guard !isRefreshing else { return }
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

    func startPeriodicRefresh(every interval: TimeInterval = 300) {
        guard periodicRefreshTask == nil else { return }
        periodicRefreshTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: UInt64(interval * 1_000_000_000))
                guard !Task.isCancelled else { break }
                await self?.refreshNow()
            }
        }
    }
}
