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

    private static let codexScriptCandidates = ["codex-quota.py", "codex-quota.sh", "codex-quota"]
    private static let claudeScriptCandidates = ["claude-quota.py", "claude-quota.sh", "claude-quota"]
    private static let bundledCodexExecutablePath = "/Applications/Codex.app/Contents/Resources/codex"
    private static let codexLocalUsageCommand = #"""
python3 - <<'PY'
import datetime
import json
import os
import pathlib
import sys

root = pathlib.Path.home() / ".codex"
if not root.exists():
    sys.exit("Codex data directory not found")

paths = []
for name in ("session_index.jsonl",):
    path = root / name
    if path.exists():
        paths.append(path)
for directory_name in ("sessions", "archived_sessions"):
    directory = root / directory_name
    if directory.exists():
        paths.extend(path for path in directory.rglob("*.jsonl") if path.is_file())

latest = None
latest_mtime = 0.0
for path in paths:
    try:
        mtime = path.stat().st_mtime
    except OSError:
        continue
    if mtime < latest_mtime and latest is not None:
        continue
    try:
        with path.open("r", encoding="utf-8", errors="replace") as handle:
            for line in handle:
                if '"rate_limits"' not in line:
                    continue
                try:
                    event = json.loads(line)
                except json.JSONDecodeError:
                    continue
                limits = event.get("rate_limits")
                if not limits:
                    payload = event.get("payload")
                    if isinstance(payload, dict):
                        limits = payload.get("rate_limits")
                if not limits:
                    continue
                latest = limits
                latest_mtime = mtime
    except OSError:
        continue

if not latest:
    sys.exit("Codex usage data not found yet. Start or resume a Codex session, then refresh.")

primary = latest.get("primary") or {}
secondary = latest.get("secondary") or {}

def percent(value):
    try:
        return max(0, min(100, int(round(float(value)))))
    except (TypeError, ValueError):
        return None

def iso_from_epoch(value):
    try:
        epoch = float(value)
    except (TypeError, ValueError):
        return None
    return datetime.datetime.fromtimestamp(epoch, datetime.timezone.utc).isoformat()

session_percent = percent(primary.get("used_percent"))
weekly_percent = percent(secondary.get("used_percent"))
if session_percent is None or weekly_percent is None:
    sys.exit("Codex usage data is missing percentages")

print(json.dumps({
    "sessionPercent": session_percent,
    "weeklyPercent": weekly_percent,
    "sessionResetAt": iso_from_epoch(primary.get("resets_at")),
    "weeklyResetAt": iso_from_epoch(secondary.get("resets_at")),
}))
PY
"""#

    public init(fileManager: FileManager = .default, defaults: UserDefaults = .standard) {
        self.fileManager = fileManager
        self.defaults = defaults
    }

    /// `~/Library/Application Support/AIUsageTracker`
    public static func applicationSupportDirectory(homeDirectory: URL = FileManager.default.homeDirectoryForCurrentUser) -> URL {
        homeDirectory
            .appendingPathComponent("Library/Application Support/AIUsageTracker", isDirectory: true)
    }

    /// Documented primary path for a Codex quota script (first checked at runtime).
    public func preferredCodexQuotaScriptURL(homeDirectory: URL = FileManager.default.homeDirectoryForCurrentUser) -> URL {
        Self.applicationSupportDirectory(homeDirectory: homeDirectory).appendingPathComponent("codex-quota.py")
    }

    /// Documented primary path for a Claude quota script (optional; `ccusage` is used when absent).
    public func preferredClaudeQuotaScriptURL(homeDirectory: URL = FileManager.default.homeDirectoryForCurrentUser) -> URL {
        Self.applicationSupportDirectory(homeDirectory: homeDirectory).appendingPathComponent("claude-quota.py")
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
        if let url = firstReadableQuotaScript(homeDirectory: homeDirectory, fileNames: Self.codexScriptCandidates) {
            return ProviderCommand(executableURL: url, arguments: [], name: "Codex")
        }

        if let command = pathLookupCommand(binaryName: "codex-quota", providerName: "Codex") {
            return command
        }

        if isCodexInstalled(homeDirectory: homeDirectory) {
            return ProviderCommand(
                executableURL: URL(fileURLWithPath: "/bin/zsh"),
                arguments: ["-lc", Self.codexLocalUsageCommand],
                name: "Codex"
            )
        }

        return nil
    }

    private func resolveClaude(homeDirectory: URL) -> ProviderCommand? {
        if let url = firstReadableQuotaScript(homeDirectory: homeDirectory, fileNames: Self.claudeScriptCandidates) {
            return ProviderCommand(executableURL: url, arguments: [], name: "Claude Code")
        }

        if let command = pathLookupCommand(binaryName: "claude-quota", providerName: "Claude Code") {
            return command
        }

        let ccusageCommand = "command -v ccusage >/dev/null 2>&1 && ccusage --json"
        return ProviderCommand(executableURL: URL(fileURLWithPath: "/bin/zsh"), arguments: ["-lc", ccusageCommand], name: "Claude Code")
    }

    private func pathLookupCommand(binaryName: String, providerName: String) -> ProviderCommand? {
        let pathValue = ProcessInfo.processInfo.environment["PATH"] ?? ""
        let searchPaths = pathValue
            .split(separator: ":")
            .map(String.init)
            + ["/opt/homebrew/bin", "/usr/local/bin", "/usr/bin", "/bin"]

        for directory in searchPaths {
            let url = URL(fileURLWithPath: directory).appendingPathComponent(binaryName)
            if fileManager.isExecutableFile(atPath: url.path) {
                return ProviderCommand(executableURL: url, arguments: [], name: providerName)
            }
        }

        return nil
    }

    private func firstReadableQuotaScript(homeDirectory: URL, fileNames: [String]) -> URL? {
        let base = Self.applicationSupportDirectory(homeDirectory: homeDirectory)
        for name in fileNames {
            let url = base.appendingPathComponent(name)
            if fileManager.isReadableFile(atPath: url.path) {
                return url
            }
        }
        return nil
    }

    private func isCodexInstalled(homeDirectory: URL) -> Bool {
        if pathLookupCommand(binaryName: "codex", providerName: "Codex") != nil {
            return true
        }

        if fileManager.isExecutableFile(atPath: Self.bundledCodexExecutablePath) {
            return true
        }

        let codexHome = homeDirectory.appendingPathComponent(".codex", isDirectory: true)
        return fileManager.fileExists(atPath: codexHome.path)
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
