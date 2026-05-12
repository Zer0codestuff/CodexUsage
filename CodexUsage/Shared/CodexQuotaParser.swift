import Foundation

public enum CodexQuotaParserError: Error, LocalizedError, Equatable {
    case malformedOutput(String)

    public var errorDescription: String? {
        switch self {
        case .malformedOutput(let output): "Could not parse Codex quota output: \(output)"
        }
    }
}

public enum CodexQuotaParser {
    public static func parse(_ output: String, now: Date = Date(), calendar: Calendar = .current, timeZone: TimeZone = .current, providerName: String = "Hermes") throws -> CodexQuotaSnapshot {
        let trimmed = output.trimmingCharacters(in: .whitespacesAndNewlines)
        if let jsonData = trimmed.data(using: .utf8), trimmed.first == "{" {
            return try parseJSON(jsonData, rawOutput: trimmed, now: now, providerName: providerName)
        }

        let pattern = #"(?:session|current)\s+(\d+)%\s*\(reset\s+(\d{2}-\d{2}\s+\d{2}:\d{2})\)\s*;\s*weekly\s+(\d+)%\s*\(reset\s+(\d{2}-\d{2}\s+\d{2}:\d{2})\)"#
        let regex = try NSRegularExpression(pattern: pattern, options: [.caseInsensitive])
        guard let match = regex.firstMatch(in: trimmed, range: NSRange(trimmed.startIndex..., in: trimmed)), match.numberOfRanges == 5 else {
            throw CodexQuotaParserError.malformedOutput(trimmed)
        }

        func string(_ index: Int) -> String? {
            guard let range = Range(match.range(at: index), in: trimmed) else { return nil }
            return String(trimmed[range])
        }

        guard let sessionString = string(1), let sessionPercent = Int(sessionString),
              let sessionResetString = string(2),
              let weeklyString = string(3), let weeklyPercent = Int(weeklyString),
              let weeklyResetString = string(4),
              (0...100).contains(sessionPercent),
              (0...100).contains(weeklyPercent) else {
            throw CodexQuotaParserError.malformedOutput(trimmed)
        }

        let sessionReset = try ResetDateResolver.resolve(sessionResetString, now: now, calendar: calendar, timeZone: timeZone)
        let weeklyReset = try ResetDateResolver.resolve(weeklyResetString, now: now, calendar: calendar, timeZone: timeZone)
        let status: QuotaStatus = sessionPercent < 15 || weeklyPercent < 20 ? .lowQuota : .ready

        return CodexQuotaSnapshot(
            sessionPercent: sessionPercent,
            weeklyPercent: weeklyPercent,
            sessionResetAt: sessionReset,
            weeklyResetAt: weeklyReset,
            lastUpdatedAt: now,
            providerName: providerName,
            rawOutput: trimmed,
            status: status
        )
    }

    private struct JSONSnapshot: Decodable {
        let sessionPercent: Int?
        let currentPercent: Int?
        let weeklyPercent: Int?
        let sessionResetAt: Date?
        let currentResetAt: Date?
        let weeklyResetAt: Date?

        var resolvedSessionPercent: Int? { sessionPercent ?? currentPercent }
        var resolvedSessionResetAt: Date? { sessionResetAt ?? currentResetAt }
    }

    private static func parseJSON(_ data: Data, rawOutput: String, now: Date, providerName: String) throws -> CodexQuotaSnapshot {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        do {
            let decoded = try decoder.decode(JSONSnapshot.self, from: data)
            guard let sessionPercent = decoded.resolvedSessionPercent,
                  let weeklyPercent = decoded.weeklyPercent,
                  (0...100).contains(sessionPercent),
                  (0...100).contains(weeklyPercent) else {
                throw CodexQuotaParserError.malformedOutput(rawOutput)
            }
            return CodexQuotaSnapshot(
                sessionPercent: sessionPercent,
                weeklyPercent: weeklyPercent,
                sessionResetAt: decoded.resolvedSessionResetAt,
                weeklyResetAt: decoded.weeklyResetAt,
                lastUpdatedAt: now,
                providerName: providerName,
                rawOutput: rawOutput,
                status: sessionPercent < 15 || weeklyPercent < 20 ? .lowQuota : .ready
            )
        } catch {
            throw CodexQuotaParserError.malformedOutput(rawOutput)
        }
    }
}
