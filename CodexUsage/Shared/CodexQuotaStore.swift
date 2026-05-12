import Foundation

public final class CodexQuotaStore {
    public static let appGroupID = "group.com.zer0.codexusage"
    private static let snapshotKey = "codexQuotaSnapshot"

    private let defaults: UserDefaults
    private let fallbackURL: URL

    public init(
        defaults: UserDefaults? = UserDefaults(suiteName: CodexQuotaStore.appGroupID),
        fallbackURL: URL = CodexQuotaStore.defaultFallbackURL()
    ) {
        self.defaults = defaults ?? .standard
        self.fallbackURL = fallbackURL
    }

    public static func defaultFallbackURL(homeDirectory: URL = FileManager.default.homeDirectoryForCurrentUser) -> URL {
        homeDirectory
            .appendingPathComponent("Library", isDirectory: true)
            .appendingPathComponent("Application Support", isDirectory: true)
            .appendingPathComponent("CodexUsage", isDirectory: true)
            .appendingPathComponent("snapshot.json", isDirectory: false)
    }

    public func loadSnapshot() -> CodexQuotaSnapshot? {
        if let data = defaults.data(forKey: Self.snapshotKey),
           let snapshot = try? JSONDecoder().decode(CodexQuotaSnapshot.self, from: data) {
            return snapshot
        }

        guard let data = try? Data(contentsOf: fallbackURL) else { return nil }
        return try? JSONDecoder().decode(CodexQuotaSnapshot.self, from: data)
    }

    public func saveSnapshot(_ snapshot: CodexQuotaSnapshot) throws {
        let data = try JSONEncoder().encode(snapshot)
        defaults.set(data, forKey: Self.snapshotKey)

        let directory = fallbackURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try data.write(to: fallbackURL, options: [.atomic])
    }

    public func clearSnapshot() {
        defaults.removeObject(forKey: Self.snapshotKey)
        try? FileManager.default.removeItem(at: fallbackURL)
    }
}
