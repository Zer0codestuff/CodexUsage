import Foundation

public struct ProviderCommand: Equatable, Sendable {
    public let executableURL: URL
    public let arguments: [String]
    public let name: String
}

public enum UsageProviderKind: String, CaseIterable, Sendable {
    case codex
    case claude
    case custom

    public var displayName: String {
        switch self {
        case .codex: "Codex"
        case .claude: "Claude Code"
        case .custom: "Custom"
        }
    }
}

public final class ProviderCommandResolver {
    private let fileManager: FileManager
    private let defaults: UserDefaults
    private let customProviderKey = "customProviderCommand"
    private let selectedProviderKey = "selectedProviderKind"

    public init(fileManager: FileManager = .default, defaults: UserDefaults = .standard) {
        self.fileManager = fileManager
        self.defaults = defaults
    }

    public func defaultHermesProviderURL(homeDirectory: URL = FileManager.default.homeDirectoryForCurrentUser) -> URL {
        homeDirectory.appendingPathComponent(".hermes/scripts/codex-quota.py")
    }

    public func defaultClaudeProviderURL(homeDirectory: URL = FileManager.default.homeDirectoryForCurrentUser) -> URL {
        homeDirectory.appendingPathComponent(".hermes/scripts/claude-quota.py")
    }

    public func resolve(homeDirectory: URL = FileManager.default.homeDirectoryForCurrentUser) -> ProviderCommand? {
        switch selectedProviderKind() {
        case .codex:
            return resolveCodex(homeDirectory: homeDirectory)
        case .claude:
            return resolveClaude(homeDirectory: homeDirectory)
        case .custom:
            return resolveCustom()
        }
    }

    private func resolveCustom() -> ProviderCommand? {
        if let custom = defaults.string(forKey: customProviderKey), !custom.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return ProviderCommand(executableURL: URL(fileURLWithPath: "/bin/zsh"), arguments: ["-lc", custom], name: "Custom")
        }
        return nil
    }

    private func resolveCodex(homeDirectory: URL) -> ProviderCommand? {
        let defaultURL = defaultHermesProviderURL(homeDirectory: homeDirectory)
        if fileManager.isReadableFile(atPath: defaultURL.path) {
            return ProviderCommand(executableURL: defaultURL, arguments: [], name: "Hermes")
        }
        return nil
    }

    private func resolveClaude(homeDirectory: URL) -> ProviderCommand? {
        let defaultURL = defaultClaudeProviderURL(homeDirectory: homeDirectory)
        if fileManager.isReadableFile(atPath: defaultURL.path) {
            return ProviderCommand(executableURL: defaultURL, arguments: [], name: "Claude Code")
        }

        let ccusageCommand = "command -v ccusage >/dev/null 2>&1 && ccusage --json"
        return ProviderCommand(executableURL: URL(fileURLWithPath: "/bin/zsh"), arguments: ["-lc", ccusageCommand], name: "Claude Code")
    }

    public func selectedProviderKind() -> UsageProviderKind {
        guard let rawValue = defaults.string(forKey: selectedProviderKey),
              let kind = UsageProviderKind(rawValue: rawValue) else {
            return .codex
        }
        return kind
    }

    public func setSelectedProviderKind(_ kind: UsageProviderKind) {
        defaults.set(kind.rawValue, forKey: selectedProviderKey)
    }

    public func setCustomProviderCommand(_ command: String?) {
        defaults.set(command, forKey: customProviderKey)
    }

    public func customProviderCommand() -> String {
        defaults.string(forKey: customProviderKey) ?? ""
    }
}
