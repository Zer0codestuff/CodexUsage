import WidgetKit
import SwiftUI

struct CodexUsageEntry: TimelineEntry {
    let date: Date
    let snapshot: CodexQuotaSnapshot?
}

struct CodexUsageWidgetProvider: TimelineProvider {
    private let store = CodexQuotaStore()

    func placeholder(in context: Context) -> CodexUsageEntry {
        CodexUsageEntry(date: Date(), snapshot: .sample)
    }

    func getSnapshot(in context: Context, completion: @escaping (CodexUsageEntry) -> Void) {
        completion(CodexUsageEntry(date: Date(), snapshot: store.loadSnapshot() ?? .sample))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<CodexUsageEntry>) -> Void) {
        let snapshot = store.loadSnapshot()
        let now = Date()
        let entries = (0..<6).map { offset in
            CodexUsageEntry(date: now.addingTimeInterval(Double(offset) * 300), snapshot: snapshot)
        }
        completion(Timeline(entries: entries, policy: .after(now.addingTimeInterval(300))))
    }
}

@main
struct CodexUsageWidget: Widget {
    let kind = "CodexUsageWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: CodexUsageWidgetProvider()) { entry in
            CodexUsageWidgetView(snapshot: entry.snapshot)
        }
        .configurationDisplayName("AI Usage Tracker")
        .description("Track Codex and Claude Code quota usage at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
