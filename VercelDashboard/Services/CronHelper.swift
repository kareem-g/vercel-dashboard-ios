import Foundation

/// Next-run computation for Vercel cron schedules ("0 * * * *").
/// The public API returns the schedule string, never a next-run time,
/// so v6 showed the schedule itself. This parses the five fields
/// (minute hour day-of-month month day-of-week) — `*`, `*/n`, ranges,
/// lists — and scans forward minute by minute (max ~1 year) for the
/// next fire time. Returns nil for an unparseable schedule.
enum CronHelper {
    static func nextRunDate(schedule: String, from date: Date = Date()) -> Date? {
        let parts = schedule.split(separator: " ").map(String.init)
        guard parts.count == 5,
              let minutes = parseField(parts[0], range: 0...59),
              let hours = parseField(parts[1], range: 0...23),
              let days = parseField(parts[2], range: 1...31),
              let months = parseField(parts[3], range: 1...12),
              let weekdays = parseField(parts[4], range: 0...7) else { return nil }
        var weekdaySet = weekdays
        if weekdaySet.contains(7) { weekdaySet.insert(0) } // 7 == Sunday

        let domRestricted = parts[2] != "*"
        let dowRestricted = parts[4] != "*"
        let calendar = Calendar.current
        // Start at the next whole minute.
        var cursor = calendar.date(byAdding: .minute, value: 1, to: date) ?? date
        cursor = calendar.date(from: calendar.dateComponents([.year, .month, .day, .hour, .minute], from: cursor)) ?? cursor
        for _ in 0..<(366 * 24 * 60) {
            let c = calendar.dateComponents([.minute, .hour, .day, .month, .weekday], from: cursor)
            guard let minute = c.minute, let hour = c.hour, let day = c.day,
                  let month = c.month, let weekday = c.weekday else { return nil }
            let domMatch = days.contains(day)
            let dowMatch = weekdaySet.contains(weekday - 1)
            let dayMatch: Bool
            if domRestricted && dowRestricted { dayMatch = domMatch || dowMatch }
            else if domRestricted { dayMatch = domMatch }
            else if dowRestricted { dayMatch = dowMatch }
            else { dayMatch = true }
            if minutes.contains(minute) && hours.contains(hour) && months.contains(month) && dayMatch {
                return cursor
            }
            guard let next = calendar.date(byAdding: .minute, value: 1, to: cursor) else { return nil }
            cursor = next
        }
        return nil
    }

    static func nextRunLabel(schedule: String, from date: Date = Date()) -> String {
        guard let next = nextRunDate(schedule: schedule, from: date) else { return schedule }
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter.localizedString(for: next, relativeTo: date)
    }

    private static func parseField(_ field: String, range: ClosedRange<Int>) -> Set<Int>? {
        var out = Set<Int>()
        for chunk in field.split(separator: ",") {
            let text = String(chunk)
            let stepParts = text.split(separator: "/")
            let step = stepParts.count == 2 ? Int(stepParts[1]) : 1
            guard let step, step > 0 else { return nil }
            let base = stepParts.count == 2 ? String(stepParts[0]) : text
            let values: [Int]
            if base == "*" {
                values = Array(range)
            } else if base.contains("-") {
                let bounds = base.split(separator: "-")
                guard bounds.count == 2, let lo = Int(bounds[0]), let hi = Int(bounds[1]), lo <= hi else { return nil }
                values = Array(lo...hi)
            } else if let single = Int(base) {
                values = [single]
            } else {
                return nil
            }
            for (index, value) in values.enumerated() where index % step == 0 {
                guard range.contains(value) else { return nil }
                out.insert(value)
            }
        }
        return out.isEmpty ? nil : out
    }
}
