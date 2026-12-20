import WidgetKit
import Foundation

struct TimeProEntry: TimelineEntry {
    let date: Date
    let snapshot: ProgressSnapshot
}

enum TimeProTimeline {
    static func make(from start: Date = Date(), calendar: Calendar = .current) -> Timeline<TimeProEntry> {
        var entries: [TimeProEntry] = []
        let aligned = calendar.dateInterval(of: .minute, for: start)?.start ?? start

        for offset in 0..<60 {
            guard let date = calendar.date(byAdding: .minute, value: offset, to: aligned) else { continue }
            let instant = offset == 0 ? start : date
            entries.append(TimeProEntry(date: instant, snapshot: ProgressCalculator.snapshot(at: instant, calendar: calendar)))
        }

        if entries.isEmpty {
            entries = [TimeProEntry(date: start, snapshot: ProgressCalculator.snapshot(at: start, calendar: calendar))]
        }

        return Timeline(entries: entries, policy: .atEnd)
    }
}

struct TimeProProvider: TimelineProvider {
    func placeholder(in context: Context) -> TimeProEntry {
        let now = Date()
        return TimeProEntry(date: now, snapshot: ProgressCalculator.snapshot(at: now))
    }

    func getSnapshot(in context: Context, completion: @escaping (TimeProEntry) -> Void) {
        let now = Date()
        completion(TimeProEntry(date: now, snapshot: ProgressCalculator.snapshot(at: now)))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TimeProEntry>) -> Void) {
        completion(TimeProTimeline.make())
    }
}
