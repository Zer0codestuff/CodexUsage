import Foundation

public final class CodexQuotaStore {
    public static let appGroupID = "group.com.zer0.aiusagetracker"
    private static let snapshotKey = "codexQuotaSnapshot"
    private static let snapshotFileName = "snapshot.json"

    private let defaults: UserDefaults?
    private let sharedSnapshotURL: URL?
    private let fallbackURL: URL
    private let additionalFallbackURLs: [URL]

    public init(
        defaults: UserDefaults? = UserDefaults(suiteName: CodexQuotaStore.appGroupID),
        sharedContainerURL: URL? = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: CodexQuotaStore.appGroupID),
        fallbackURL: URL = CodexQuotaStore.defaultFallbackURL(),
        additionalFallbackURLs: [URL] = CodexQuotaStore.defaultAdditionalFallbackURLs()
    ) {
        self.defaults = defaults
        self.sharedSnapshotURL = sharedContainerURL?.appendingPathComponent(Self.snapshotFileName, isDirectory: false)
        self.fallbackURL = fallbackURL
        self.additionalFallbackURLs = additionalFallbackURLs
    }

    public static func defaultFallbackURL(homeDirectory: URL = FileManager.default.homeDirectoryForCurrentUser) -> URL {
        homeDirectory
            .appendingPathComponent("Library", isDirectory: true)
            .appendingPathComponent("Application Support", isDirectory: true)
            .appendingPathComponent("AIUsageTracker", isDirectory: true)
            .appendingPathComponent("snapshot.json", isDirectory: false)
    }

    public static func widgetExtensionFallbackURL(homeDirectory: URL = FileManager.default.homeDirectoryForCurrentUser) -> URL {
        homeDirectory
            .appendingPathComponent("Library", isDirectory: true)
            .appendingPathComponent("Containers", isDirectory: true)
            .appendingPathComponent("com.zer0.aiusagetracker.widget", isDirectory: true)
            .appendingPathComponent("Data", isDirectory: true)
            .appendingPathComponent("Library", isDirectory: true)
            .appendingPathComponent("Application Support", isDirectory: true)
            .appendingPathComponent("AIUsageTracker", isDirectory: true)
            .appendingPathComponent(Self.snapshotFileName, isDirectory: false)
    }

    public static func defaultAdditionalFallbackURLs() -> [URL] {
        [widgetExtensionFallbackURL()]
    }

    public var isAppGroupAvailable: Bool {
        defaults != nil || sharedSnapshotURL != nil
    }

    public func loadSnapshot() -> CodexQuotaSnapshot? {
        if let data = defaults?.data(forKey: Self.snapshotKey),
           let snapshot = try? JSONDecoder().decode(CodexQuotaSnapshot.self, from: data) {
            return snapshot
        }

        if let sharedSnapshotURL,
           let data = try? Data(contentsOf: sharedSnapshotURL),
           let snapshot = try? JSONDecoder().decode(CodexQuotaSnapshot.self, from: data) {
            return snapshot
        }

        if let data = try? Data(contentsOf: fallbackURL),
           let snapshot = try? JSONDecoder().decode(CodexQuotaSnapshot.self, from: data) {
            return snapshot
        }

        for url in additionalFallbackURLs {
            if let data = try? Data(contentsOf: url),
               let snapshot = try? JSONDecoder().decode(CodexQuotaSnapshot.self, from: data) {
                return snapshot
            }
        }

        return nil
    }

    public func saveSnapshot(_ snapshot: CodexQuotaSnapshot) throws {
        let data = try JSONEncoder().encode(snapshot)
        defaults?.set(data, forKey: Self.snapshotKey)

        if let sharedSnapshotURL {
            try write(data, to: sharedSnapshotURL)
        }

        try write(data, to: fallbackURL)
        for url in additionalFallbackURLs where url != fallbackURL {
            try? write(data, to: url)
        }
    }

    private func write(_ data: Data, to url: URL) throws {
        let directory = url.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try data.write(to: url, options: [.atomic])
    }

    public func clearSnapshot() {
        defaults?.removeObject(forKey: Self.snapshotKey)
        if let sharedSnapshotURL {
            try? FileManager.default.removeItem(at: sharedSnapshotURL)
        }
        try? FileManager.default.removeItem(at: fallbackURL)
        for url in additionalFallbackURLs {
            try? FileManager.default.removeItem(at: url)
        }
    }
}
