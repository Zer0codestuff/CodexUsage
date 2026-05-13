import XCTest

final class CodexQuotaCoreTests: XCTestCase {
    func testParsesStandardTextOutput() throws {
        let now = ISO8601DateFormatter().date(from: "2026-05-12T11:12:00+02:00")!
        let snapshot = try CodexQuotaParser.parse(
            "Codex quota: session 46% (reset 05-12 12:07); weekly 78% (reset 05-15 19:44)",
            now: now,
            calendar: Calendar(identifier: .gregorian),
            timeZone: TimeZone(secondsFromGMT: 7200)!,
            providerName: "Test"
        )

        XCTAssertEqual(snapshot.sessionPercent, 46)
        XCTAssertEqual(snapshot.weeklyPercent, 78)
        XCTAssertEqual(snapshot.providerName, "Test")
        XCTAssertEqual(snapshot.status, .ready)
        XCTAssertEqual(snapshot.rawOutput, "Codex quota: session 46% (reset 05-12 12:07); weekly 78% (reset 05-15 19:44)")
    }

    func testLowQuotaStatusWhenSessionOrWeeklyIsLow() throws {
        let snapshot = try CodexQuotaParser.parse(
            "Codex quota: session 14% (reset 05-12 12:07); weekly 78% (reset 05-15 19:44)",
            now: Date(),
            calendar: Calendar(identifier: .gregorian),
            timeZone: TimeZone.current,
            providerName: "Test"
        )
        XCTAssertEqual(snapshot.status, .lowQuota)
    }

    func testRejectsMalformedText() {
        XCTAssertThrowsError(try CodexQuotaParser.parse(
            "not quota",
            now: Date(),
            calendar: Calendar(identifier: .gregorian),
            timeZone: TimeZone.current,
            providerName: "Test"
        ))
    }

    func testRejectsOutOfRangePercentages() {
        XCTAssertThrowsError(try CodexQuotaParser.parse(
            "Codex quota: session 101% (reset 05-12 12:07); weekly 78% (reset 05-15 19:44)",
            now: Date(),
            calendar: Calendar(identifier: .gregorian),
            timeZone: TimeZone.current,
            providerName: "Test"
        ))
    }

    func testResetDateResolverUsesCurrentYear() throws {
        var calendar = Calendar(identifier: .gregorian)
        let timeZone = TimeZone(secondsFromGMT: 7200)!
        calendar.timeZone = timeZone
        let now = ISO8601DateFormatter().date(from: "2026-05-12T11:12:00+02:00")!
        let resolved = try ResetDateResolver.resolve("05-12 12:07", now: now, calendar: calendar, timeZone: timeZone)
        let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: resolved)
        XCTAssertEqual(components.year, 2026)
        XCTAssertEqual(components.month, 5)
        XCTAssertEqual(components.day, 12)
        XCTAssertEqual(components.hour, 12)
        XCTAssertEqual(components.minute, 7)
    }

    func testRelativeResetFormatter() {
        let base = Date(timeIntervalSince1970: 0)
        XCTAssertEqual(RelativeResetFormatter.string(until: base.addingTimeInterval(90 * 60), now: base), "1h 30m")
        XCTAssertEqual(RelativeResetFormatter.string(until: base.addingTimeInterval((6 * 24 + 8) * 3600), now: base), "6d 8h")
        XCTAssertEqual(RelativeResetFormatter.string(until: nil, now: base), "Reset unknown")
    }

    func testStoreRoundTripWithInjectedDefaults() throws {
        let defaults = UserDefaults(suiteName: "AIUsageTrackerTests-\(UUID().uuidString)")!
        let fallback = FileManager.default.temporaryDirectory
            .appendingPathComponent("AIUsageTrackerTests-\(UUID().uuidString)")
            .appendingPathComponent("snapshot.json")
        let store = CodexQuotaStore(defaults: defaults, sharedContainerURL: nil, fallbackURL: fallback, additionalFallbackURLs: [])
        store.clearSnapshot()

        let snapshot = CodexQuotaSnapshot.sample
        try store.saveSnapshot(snapshot)

        XCTAssertEqual(store.loadSnapshot(), snapshot)
        XCTAssertTrue(FileManager.default.fileExists(atPath: fallback.path))
        store.clearSnapshot()
        XCTAssertNil(store.loadSnapshot())
    }

    func testProviderCommandResolverPreferredCodexScriptPath() {
        let resolver = ProviderCommandResolver(fileManager: .default, defaults: UserDefaults(suiteName: "AIUsageTrackerTests-\(UUID().uuidString)")!)
        let candidate = resolver.preferredCodexQuotaScriptURL(homeDirectory: URL(fileURLWithPath: "/Users/example"))
        XCTAssertEqual(candidate.path, "/Users/example/Library/Application Support/AIUsageTracker/codex-quota.py")
    }

    func testParsesClaudeCurrentTextOutput() throws {
        let now = ISO8601DateFormatter().date(from: "2026-05-12T11:12:00+02:00")!
        let snapshot = try CodexQuotaParser.parse(
            "Claude Code usage: current 50% (reset 05-12 12:07); weekly 11% (reset 05-15 19:44)",
            now: now,
            calendar: Calendar(identifier: .gregorian),
            timeZone: TimeZone(secondsFromGMT: 7200)!,
            providerName: "Claude Code"
        )

        XCTAssertEqual(snapshot.sessionPercent, 50)
        XCTAssertEqual(snapshot.weeklyPercent, 11)
        XCTAssertEqual(snapshot.providerName, "Claude Code")
    }

    func testProviderCommandResolverPreferredClaudeScriptPath() {
        let resolver = ProviderCommandResolver(fileManager: .default, defaults: UserDefaults(suiteName: "AIUsageTrackerTests-\(UUID().uuidString)")!)
        let candidate = resolver.preferredClaudeQuotaScriptURL(homeDirectory: URL(fileURLWithPath: "/Users/example"))
        XCTAssertEqual(candidate.path, "/Users/example/Library/Application Support/AIUsageTracker/claude-quota.py")
    }
}
