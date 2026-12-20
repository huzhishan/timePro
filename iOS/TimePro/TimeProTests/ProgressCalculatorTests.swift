import XCTest

final class ProgressCalculatorTests: XCTestCase {
    func testNormalDayNoonIsHalfway() {
        let calendar = utcCalendar()
        let date = makeDate(calendar, year: 2026, month: 6, day: 15, hour: 12, minute: 0, second: 0)
        let snapshot = ProgressCalculator.snapshot(at: date, calendar: calendar)

        XCTAssertEqual(snapshot.dailyPercent, 50, accuracy: 0.000_001)
        XCTAssertEqual(snapshot.dayEnd.timeIntervalSince(snapshot.dayStart), 24 * 60 * 60, accuracy: 0.001)
    }

    func testYearBoundaryStartsNewYearAtZero() {
        let calendar = utcCalendar()
        let lastInstant = makeDate(calendar, year: 2026, month: 12, day: 31, hour: 23, minute: 59, second: 59)
        let midnight = makeDate(calendar, year: 2027, month: 1, day: 1, hour: 0, minute: 0, second: 0)

        let before = ProgressCalculator.snapshot(at: lastInstant, calendar: calendar)
        let after = ProgressCalculator.snapshot(at: midnight, calendar: calendar)

        XCTAssertGreaterThan(before.yearlyPercent, 99.99)
        XCTAssertLessThanOrEqual(before.yearlyPercent, 100)
        XCTAssertEqual(after.yearlyPercent, 0, accuracy: 0.000_001)
        XCTAssertEqual(after.dailyPercent, 0, accuracy: 0.000_001)
        XCTAssertEqual(ProgressCalculator.percent(now: midnight, start: before.yearStart, end: before.yearEnd), 0, accuracy: 0.000_001)
    }

    func testLeapDayUses366DayYear() {
        let calendar = utcCalendar()
        let leapNoon = makeDate(calendar, year: 2024, month: 2, day: 29, hour: 12, minute: 0, second: 0)
        let snapshot = ProgressCalculator.snapshot(at: leapNoon, calendar: calendar)

        let yearLength = snapshot.yearEnd.timeIntervalSince(snapshot.yearStart)
        XCTAssertEqual(yearLength, 366 * 24 * 60 * 60, accuracy: 0.001)

        // Jan 31 + Feb 28 + 12 hours = 59.5 days from Jan 1 00:00.
        let expected = 59.5 / 366 * 100
        XCTAssertEqual(snapshot.yearlyPercent, expected, accuracy: 0.000_001)
        XCTAssertEqual(snapshot.dailyPercent, 50, accuracy: 0.000_001)

        let nonLeap = utcCalendar()
        let nonLeapNoon = makeDate(nonLeap, year: 2025, month: 3, day: 1, hour: 0, minute: 0, second: 0)
        let nonLeapSnapshot = ProgressCalculator.snapshot(at: nonLeapNoon, calendar: nonLeap)
        XCTAssertEqual(nonLeapSnapshot.yearEnd.timeIntervalSince(nonLeapSnapshot.yearStart), 365 * 24 * 60 * 60, accuracy: 0.001)
    }

    func testDaylightSavingSpringForwardUses23HourDay() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "America/New_York"))
        calendar.locale = Locale(identifier: "en_US_POSIX")

        // 2026-03-08: clocks jump from 02:00 to 03:00 in America/New_York.
        let noon = makeDate(calendar, year: 2026, month: 3, day: 8, hour: 12, minute: 0, second: 0)
        let snapshot = ProgressCalculator.snapshot(at: noon, calendar: calendar)
        let dayLength = snapshot.dayEnd.timeIntervalSince(snapshot.dayStart)

        XCTAssertEqual(dayLength, 23 * 60 * 60, accuracy: 0.001)
        // Midnight EST to noon EDT is 11 elapsed hours on a 23-hour day.
        XCTAssertEqual(snapshot.dailyPercent, 11.0 / 23.0 * 100, accuracy: 0.000_001)
        XCTAssertNotEqual(snapshot.dailyPercent, 50, accuracy: 0.01)
    }

    func testDaylightSavingFallBackUses25HourDay() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "America/New_York"))
        calendar.locale = Locale(identifier: "en_US_POSIX")

        // 2026-11-01: clocks fall back from 02:00 to 01:00.
        let noon = makeDate(calendar, year: 2026, month: 11, day: 1, hour: 12, minute: 0, second: 0)
        let snapshot = ProgressCalculator.snapshot(at: noon, calendar: calendar)
        let dayLength = snapshot.dayEnd.timeIntervalSince(snapshot.dayStart)

        XCTAssertEqual(dayLength, 25 * 60 * 60, accuracy: 0.001)
        // Midnight EDT to noon EST is 13 elapsed hours on a 25-hour day.
        XCTAssertEqual(snapshot.dailyPercent, 13.0 / 25.0 * 100, accuracy: 0.000_001)
    }

    func testIslamicCalendarUsesGregorianYearStart() throws {
        var islamic = Calendar(identifier: .islamicUmmAlQura)
        islamic.timeZone = try XCTUnwrap(TimeZone(identifier: "Asia/Shanghai"))
        islamic.locale = Locale(identifier: "en_US_POSIX")

        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = islamic.timeZone
        gregorian.locale = islamic.locale
        let jan1 = try XCTUnwrap(
            gregorian.date(from: DateComponents(year: 2027, month: 1, day: 1, hour: 0, minute: 0, second: 0))
        )

        let snapshot = ProgressCalculator.snapshot(at: jan1, calendar: islamic)
        XCTAssertEqual(snapshot.yearlyPercent, 0, accuracy: 0.000_001)
        XCTAssertEqual(snapshot.dailyPercent, 0, accuracy: 0.000_001)
        XCTAssertEqual(snapshot.yearStart, jan1)
    }

    func testPercentClampsAndBoundaryIsZero() {
        let start = Date(timeIntervalSince1970: 1_000)
        let end = Date(timeIntervalSince1970: 2_000)

        XCTAssertEqual(ProgressCalculator.percent(now: start, start: start, end: end), 0)
        XCTAssertEqual(ProgressCalculator.percent(now: end, start: start, end: end), 0)
        XCTAssertEqual(ProgressCalculator.percent(now: Date(timeIntervalSince1970: 1_500), start: start, end: end), 50, accuracy: 0.000_001)
        XCTAssertEqual(ProgressCalculator.percent(now: Date(timeIntervalSince1970: 900), start: start, end: end), 0)
        XCTAssertEqual(ProgressCalculator.percent(now: Date(timeIntervalSince1970: 2_100), start: start, end: end), 0)
    }

    private func utcCalendar() -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        calendar.locale = Locale(identifier: "en_US_POSIX")
        return calendar
    }

    private func makeDate(
        _ calendar: Calendar,
        year: Int,
        month: Int,
        day: Int,
        hour: Int,
        minute: Int,
        second: Int
    ) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute, second: second))!
    }
}
