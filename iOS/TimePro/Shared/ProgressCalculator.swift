import Foundation

/// Snapshot of yearly and daily progress at a single instant.
struct ProgressSnapshot: Equatable, Sendable {
    let date: Date
    /// Yearly progress in 0...100.
    let yearlyPercent: Double
    /// Daily progress in 0...100.
    let dailyPercent: Double
    let yearStart: Date
    let yearEnd: Date
    let dayStart: Date
    let dayEnd: Date

    var remainingToday: TimeInterval {
        max(0, dayEnd.timeIntervalSince(date))
    }

    var remainingYear: TimeInterval {
        max(0, yearEnd.timeIntervalSince(date))
    }
}

/// Calendar-aware progress math.
///
/// Yearly percent is elapsed time from local Gregorian January 1 00:00 of the
/// current year to local Gregorian January 1 00:00 of the next year, including
/// leap years. The supplied calendar's identifier is ignored so a non-Gregorian
/// device calendar cannot change the year being measured; its time zone is kept.
/// Daily percent is elapsed time from local start of the civil day to local
/// start of the next day, so daylight-saving days use 23- or 25-hour lengths.
/// Display values are clamped to 0...100. At an exact period boundary the new
/// period starts at 0 because `Calendar.dateInterval` uses a half-open range.
enum ProgressCalculator {
    /// Gregorian calendar that keeps the supplied time zone and locale.
    static func gregorianCalendar(from calendar: Calendar) -> Calendar {
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = calendar.timeZone
        gregorian.locale = calendar.locale
        return gregorian
    }

    static func snapshot(at date: Date = Date(), calendar: Calendar = .current) -> ProgressSnapshot {
        let calendar = gregorianCalendar(from: calendar)
        let day = calendar.dateInterval(of: .day, for: date)
            ?? DateInterval(start: date, duration: 24 * 60 * 60)
        let year = calendar.dateInterval(of: .year, for: date)
            ?? DateInterval(start: date, duration: 365 * 24 * 60 * 60)

        return ProgressSnapshot(
            date: date,
            yearlyPercent: percent(now: date, start: year.start, end: year.end),
            dailyPercent: percent(now: date, start: day.start, end: day.end),
            yearStart: year.start,
            yearEnd: year.end,
            dayStart: day.start,
            dayEnd: day.end
        )
    }

    /// Percent of the half-open interval `[start, end)` that has elapsed at `now`.
    static func percent(now: Date, start: Date, end: Date) -> Double {
        let length = end.timeIntervalSince(start)
        guard length > 0 else { return 0 }

        if now <= start {
            return 0
        }
        if now >= end {
            // Exact boundary belongs to the next period.
            return 0
        }

        let raw = now.timeIntervalSince(start) / length * 100
        return min(100, max(0, raw))
    }
}
