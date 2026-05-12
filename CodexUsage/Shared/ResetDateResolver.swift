import Foundation

enum ResetDateResolverError: Error, Equatable {
    case malformed(String)
}

public enum ResetDateResolver {
    public static func resolve(_ resetString: String, now: Date = Date(), calendar inputCalendar: Calendar = .current, timeZone: TimeZone = .current) throws -> Date {
        let pattern = #"^(\d{2})-(\d{2})\s+(\d{2}):(\d{2})$"#
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let match = regex.firstMatch(in: resetString, range: NSRange(resetString.startIndex..., in: resetString)),
              match.numberOfRanges == 5 else {
            throw ResetDateResolverError.malformed(resetString)
        }

        func int(_ index: Int) -> Int? {
            guard let range = Range(match.range(at: index), in: resetString) else { return nil }
            return Int(resetString[range])
        }

        guard let month = int(1), let day = int(2), let hour = int(3), let minute = int(4) else {
            throw ResetDateResolverError.malformed(resetString)
        }

        var calendar = inputCalendar
        calendar.timeZone = timeZone
        var components = calendar.dateComponents([.year], from: now)
        components.month = month
        components.day = day
        components.hour = hour
        components.minute = minute
        components.second = 0

        guard let candidate = calendar.date(from: components) else {
            throw ResetDateResolverError.malformed(resetString)
        }

        // If the date would be more than a month in the past, assume the reset is next year.
        if candidate.timeIntervalSince(now) < -(31 * 24 * 3600) {
            var nextYear = components
            nextYear.year = (components.year ?? calendar.component(.year, from: now)) + 1
            guard let nextCandidate = calendar.date(from: nextYear) else { return candidate }
            return nextCandidate
        }

        return candidate
    }
}
