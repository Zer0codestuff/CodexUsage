import Foundation

public struct CodexQuotaSnapshot: Codable, Equatable, Sendable {
    public let sessionPercent: Int
    public let weeklyPercent: Int
    public let sessionResetAt: Date?
    public let weeklyResetAt: Date?
    public let lastUpdatedAt: Date
    public let providerName: String
    public let rawOutput: String
    public let status: QuotaStatus

    public init(sessionPercent: Int, weeklyPercent: Int, sessionResetAt: Date?, weeklyResetAt: Date?, lastUpdatedAt: Date, providerName: String, rawOutput: String, status: QuotaStatus) {
        self.sessionPercent = sessionPercent
        self.weeklyPercent = weeklyPercent
        self.sessionResetAt = sessionResetAt
        self.weeklyResetAt = weeklyResetAt
        self.lastUpdatedAt = lastUpdatedAt
        self.providerName = providerName
        self.rawOutput = rawOutput
        self.status = status
    }

    public static var sample: CodexQuotaSnapshot {
        CodexQuotaSnapshot(
            sessionPercent: 46,
            weeklyPercent: 78,
            sessionResetAt: Date().addingTimeInterval(82 * 60),
            weeklyResetAt: Date().addingTimeInterval((6 * 24 + 8) * 3600),
            lastUpdatedAt: Date(),
            providerName: "Codex",
            rawOutput: "Codex quota: session 46% (reset 05-12 12:07); weekly 78% (reset 05-15 19:44)",
            status: .ready
        )
    }

    public static var claudeSample: CodexQuotaSnapshot {
        CodexQuotaSnapshot(
            sessionPercent: 50,
            weeklyPercent: 11,
            sessionResetAt: Date().addingTimeInterval(82 * 60),
            weeklyResetAt: Date().addingTimeInterval((6 * 24 + 8) * 3600),
            lastUpdatedAt: Date(),
            providerName: "Claude Code",
            rawOutput: "Claude Code usage: current 50% (reset 05-12 12:07); weekly 11% (reset 05-15 19:44)",
            status: .ready
        )
    }
}

public enum QuotaStatus: String, Codable, Equatable, Sendable {
    case ready
    case musing
    case lowQuota
    case stale
    case missingProvider
    case parseError
    case commandError
    case unknown

    public var displayText: String {
        switch self {
        case .ready: "Ready"
        case .musing: "Musing..."
        case .lowQuota: "Low quota"
        case .stale: "Stale data"
        case .missingProvider: "Provider missing"
        case .parseError: "Parse error"
        case .commandError: "Command error"
        case .unknown: "Unknown"
        }
    }
}
