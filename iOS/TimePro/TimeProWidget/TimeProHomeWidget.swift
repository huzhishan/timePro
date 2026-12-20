import WidgetKit
import SwiftUI

struct TimeProHomeWidget: Widget {
    let kind = "TimeProHomeWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: TimeProProvider()) { entry in
            TimeProHomeWidgetView(entry: entry)
                .containerBackground(for: .widget) {
                    WidgetBackground()
                }
        }
        .configurationDisplayName(Text("widget.displayName"))
        .description(Text("widget.description"))
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

private struct WidgetBackground: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        TimeProTheme.pageBackground(for: colorScheme)
    }
}

struct TimeProHomeWidgetView: View {
    var entry: TimeProEntry
    @Environment(\.widgetFamily) private var family
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        switch family {
        case .systemSmall:
            small
        case .systemLarge:
            large
        default:
            medium
        }
    }

    private var small: some View {
        VStack(spacing: 8) {
            ringPair(size: 54)
            percentStack(compact: true)
        }
    }

    private var medium: some View {
        HStack(spacing: 16) {
            labeledRing(
                titleKey: "yearly.title",
                percent: entry.snapshot.yearlyPercent,
                color: TimeProTheme.yearly,
                markers: true
            )
            labeledRing(
                titleKey: "daily.title",
                percent: entry.snapshot.dailyPercent,
                color: TimeProTheme.daily,
                markers: false
            )
        }
    }

    private var large: some View {
        VStack(spacing: 16) {
            Text("TimePro")
                .font(.headline)
            medium
            VStack(spacing: 4) {
                Text(String(format: String(localized: "remaining.today"), RemainingTimeFormat.today(entry.snapshot.remainingToday, calendar: ProgressCalculator.gregorianCalendar(from: .current))))
                Text(String(format: String(localized: "remaining.year"), RemainingTimeFormat.year(entry.snapshot.remainingYear, calendar: ProgressCalculator.gregorianCalendar(from: .current))))
            }
            .font(.caption)
            .multilineTextAlignment(.center)
        }
    }

    private func ringPair(size: CGFloat) -> some View {
        HStack(spacing: 10) {
            ProgressRingView(
                progress: entry.snapshot.yearlyPercent,
                color: TimeProTheme.yearly,
                track: TimeProTheme.track(for: colorScheme),
                showsQuarterMarkers: true
            )
            .frame(width: size, height: size)
            ProgressRingView(
                progress: entry.snapshot.dailyPercent,
                color: TimeProTheme.daily,
                track: TimeProTheme.track(for: colorScheme),
                showsQuarterMarkers: false
            )
            .frame(width: size, height: size)
        }
    }

    private func percentStack(compact: Bool) -> some View {
        VStack(spacing: 2) {
            Text(PercentFormat.string(entry.snapshot.yearlyPercent))
                .font(compact ? .caption.weight(.bold) : .headline.weight(.bold))
                .foregroundStyle(TimeProTheme.yearly)
                .monospacedDigit()
            Text(PercentFormat.string(entry.snapshot.dailyPercent))
                .font(compact ? .caption.weight(.bold) : .headline.weight(.bold))
                .foregroundStyle(TimeProTheme.daily)
                .monospacedDigit()
        }
    }

    private func labeledRing(titleKey: LocalizedStringKey, percent: Double, color: Color, markers: Bool) -> some View {
        VStack(spacing: 6) {
            Text(titleKey)
                .font(.caption.weight(.semibold))
                .minimumScaleFactor(0.7)
            ProgressRingView(
                progress: percent,
                color: color,
                track: TimeProTheme.track(for: colorScheme),
                showsQuarterMarkers: markers
            )
            .frame(maxWidth: 92, maxHeight: 92)
            Text(PercentFormat.string(percent))
                .font(.caption.weight(.bold))
                .foregroundStyle(color)
                .monospacedDigit()
        }
        .frame(maxWidth: .infinity)
    }
}
