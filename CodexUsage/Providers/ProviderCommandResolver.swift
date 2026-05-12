import Foundation

public struct ProviderCommand: Equatable, Sendable {
    public let executableURL: URL
    public let arguments: [String]
    public let name: String
}

public final class ProviderCommandResolver {
    private let fileManager: FileManager
    private let defaults: UserDefaults
    private let customProviderKey = "customProviderCommand"

    public init(fileManager: FileManager = .default, defaults: UserDefaults = .standard) {
        self.fileManager = fileManager
        self.defaults = defaults
    }

    public func defaultHermesProviderURL(homeDirectory: URL = FileManager.default.homeDirectoryForCurrentUser) -> URL {
        homeDirectory.appendingPathComponent(".hermes/scripts/codex-quota.py")
    }

    public func resolve(homeDirectory: URL = FileManager.default.homeDirectoryForCurrentUser) -> ProviderCommand? {
        if let custom = defaults.string(forKey: customProviderKey), !custom.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return ProviderCommand(executableURL: URL(fileURLWithPath: "/bin/zsh"), arguments: ["-lc", custom], name: "Custom")
        }
        let defaultURL = defaultHermesProviderURL(homeDirectory: homeDirectory)
        if fileManager.isReadableFile(atPath: defaultURL.path) {
            return ProviderCommand(executableURL: defaultURL, arguments: [], name: "Hermes")
        }
        return nil
    }

    public func setCustomProviderCommand(_ command: String?) {
        defaults.set(command, forKey: customProviderKey)
    }

    public func customProviderCommand() -> String {
        defaults.string(forKey: customProviderKey) ?? ""
    }
}
