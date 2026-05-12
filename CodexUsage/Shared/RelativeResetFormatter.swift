import Foundation

public enum RelativeResetFormatter {
    public static func string(until date: Date?, now: Date = Date()) -> String {
        guard let date else { return "Reset unknown" }
        let seconds = max(0, Int(date.timeIntervalSince(now)))
        if seconds == 0 { return "now" }
        let days = seconds / 86_400
        let hours = (seconds % 86_400) / 3_600
        let minutes = (seconds % 3_600) / 60
        if days > 0 { return "\(days)d \(hours)h" }
        if hours > 0 { return "\(hours)h \(minutes)m" }
        return "\(minutes)m"
    }
}
