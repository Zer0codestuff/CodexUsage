import WidgetKit
import SwiftUI

struct AIUsageTrackerEntry: TimelineEntry {
    let date: Date
    let snapshot: CodexQuotaSnapshot?
}

struct AIUsageTrackerWidgetProvider: TimelineProvider {
    private let store = CodexQuotaStore()

    func placeholder(in context: Context) -> AIUsageTrackerEntry {
        AIUsageTrackerEntry(date: Date(), snapshot: .sample)
    }

    func getSnapshot(in context: Context, completion: @escaping (AIUsageTrackerEntry) -> Void) {
        completion(AIUsageTrackerEntry(date: Date(), snapshot: store.loadSnapshot() ?? .sample))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<AIUsageTrackerEntry>) -> Void) {
        let snapshot = store.loadSnapshot()
        let now = Date()
        let entries = (0..<6).map { offset in
            AIUsageTrackerEntry(date: now.addingTimeInterval(Double(offset) * 300), snapshot: snapshot)
        }
        completion(Timeline(entries: entries, policy: .after(now.addingTimeInterval(300))))
    }
}

@main
struct AIUsageTrackerWidget: Widget {
    let kind = "AIUsageTrackerWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: AIUsageTrackerWidgetProvider()) { entry in
            AIUsageTrackerWidgetView(snapshot: entry.snapshot)
        }
        .configurationDisplayName("AI Usage Tracker")
        .description("Track Codex and Claude Code quota usage at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
