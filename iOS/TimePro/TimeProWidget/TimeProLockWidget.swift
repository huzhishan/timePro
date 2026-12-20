import WidgetKit
import SwiftUI

struct TimeProLockWidget: Widget {
    let kind = "TimeProLockWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: TimeProProvider()) { entry in
            TimeProLockWidgetView(entry: entry)
                .containerBackground(for: .widget) {
                    AccessoryWidgetBackground()
                }
        }
        .configurationDisplayName(Text("widget.lock.displayName"))
        .description(Text("widget.description"))
        .supportedFamilies([.accessoryCircular, .accessoryRectangular, .accessoryInline])
    }
}

struct TimeProLockWidgetView: View {
    var entry: TimeProEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        switch family {
        case .accessoryCircular:
            Gauge(value: entry.snapshot.dailyPercent, in: 0...100) {
                Text("daily.short")
            } currentValueLabel: {
                Text(String(format: "%.0f", entry.snapshot.dailyPercent))
            }
            .gaugeStyle(.accessoryCircular)
            .accessibilityLabel(Text(String(format: String(localized: "a11y.daily"), PercentFormat.string(entry.snapshot.dailyPercent))))
        case .accessoryInline:
            Text("\(String(localized: "yearly.short")) \(PercentFormat.string(entry.snapshot.yearlyPercent)) · \(String(localized: "daily.short")) \(PercentFormat.string(entry.snapshot.dailyPercent))")
        default:
            VStack(alignment: .leading, spacing: 2) {
                Text("\(String(localized: "yearly.short")) \(PercentFormat.string(entry.snapshot.yearlyPercent))")
                    .foregroundStyle(TimeProTheme.yearly)
                Text("\(String(localized: "daily.short")) \(PercentFormat.string(entry.snapshot.dailyPercent))")
                    .foregroundStyle(TimeProTheme.daily)
            }
            .font(.caption.weight(.semibold))
            .monospacedDigit()
            .accessibilityElement(children: .combine)
        }
    }
}
