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
            errorMessage = "Provider unavailable. For Codex, add codex-quota.py under Application Support/AIUsageTracker. For Claude Code, install ccusage or add claude-quota.py there. Or set a Custom command in Settings."
            return
        }

        do {
            let provider = ShellQuotaProvider(command: command)
            let fetched = try await provider.fetchQuota()
            let variant = resolver.selectedProviderKind().rawValue
            let newSnapshot = fetched.withThemeVariantRaw(variant)
            try store.saveSnapshot(newSnapshot)
            snapshot = newSnapshot
            WidgetCenter.shared.reloadAllTimelines()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Writes the chosen Settings provider into the shared snapshot so widgets update chrome immediately (even before a successful quota fetch).
    func persistThemeSelection(_ kind: UsageProviderKind) async {
        let base = snapshot ?? store.loadSnapshot() ?? placeholderSnapshot(for: kind)
        let merged = base.withThemeVariantRaw(kind.rawValue)
        try? store.saveSnapshot(merged)
        snapshot = merged
        WidgetCenter.shared.reloadAllTimelines()
    }

    private func placeholderSnapshot(for kind: UsageProviderKind) -> CodexQuotaSnapshot {
        CodexQuotaSnapshot(
            sessionPercent: 0,
            weeklyPercent: 0,
            sessionResetAt: nil,
            weeklyResetAt: nil,
            lastUpdatedAt: Date(),
            providerName: kind.displayName,
            rawOutput: "",
            status: .missingProvider,
            themeVariantRaw: kind.rawValue
        )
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
