import SwiftUI

enum TimeProTheme {
    static let yearly = Color(red: 52 / 255, green: 152 / 255, blue: 219 / 255)
    static let daily = Color(red: 46 / 255, green: 204 / 255, blue: 113 / 255)
    static let trackLight = Color(red: 236 / 255, green: 240 / 255, blue: 241 / 255)
    static let pageLight = Color(red: 240 / 255, green: 240 / 255, blue: 240 / 255)
    static let pageDark = Color(red: 18 / 255, green: 18 / 255, blue: 20 / 255)
    static let trackDark = Color(red: 44 / 255, green: 44 / 255, blue: 48 / 255)
    static let marker = Color.white

    static func pageBackground(for scheme: ColorScheme) -> Color {
        scheme == .dark ? pageDark : pageLight
    }

    static func track(for scheme: ColorScheme) -> Color {
        scheme == .dark ? trackDark : trackLight
    }
}

enum PercentFormat {
    static func string(_ value: Double) -> String {
        String(format: "%.3f%%", locale: Locale(identifier: "en_US_POSIX"), value)
    }
}

enum RemainingTimeFormat {
    static func today(_ interval: TimeInterval, calendar: Calendar = .current, locale: Locale = .current) -> String {
        format(interval, allowed: [.hour, .minute], calendar: calendar, locale: locale)
    }

    static func year(_ interval: TimeInterval, calendar: Calendar = .current, locale: Locale = .current) -> String {
        if interval >= 24 * 60 * 60 {
            return format(interval, allowed: [.day, .hour], calendar: calendar, locale: locale)
        }
        return format(interval, allowed: [.hour, .minute], calendar: calendar, locale: locale)
    }

    private static func format(
        _ interval: TimeInterval,
        allowed: NSCalendar.Unit,
        calendar: Calendar,
        locale: Locale
    ) -> String {
        let formatter = DateComponentsFormatter()
        formatter.calendar = {
            var copy = calendar
            copy.locale = locale
            return copy
        }()
        formatter.allowedUnits = allowed
        formatter.unitsStyle = .full
        formatter.maximumUnitCount = 2
        formatter.zeroFormattingBehavior = .dropLeading
        let seconds = max(0, interval)
        return formatter.string(from: seconds) ?? formatter.string(from: 0) ?? "0"
    }
}
