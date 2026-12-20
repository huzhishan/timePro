import SwiftUI

struct ContentView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.locale) private var locale
    @Environment(\.calendar) private var calendar

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let snapshot = ProgressCalculator.snapshot(at: context.date, calendar: calendar)
            ProgressDashboard(
                snapshot: snapshot,
                locale: locale,
                calendar: ProgressCalculator.gregorianCalendar(from: calendar)
            )
        }
        .background(TimeProTheme.pageBackground(for: colorScheme).ignoresSafeArea())
    }
}

private struct ProgressDashboard: View {
    let snapshot: ProgressSnapshot
    let locale: Locale
    let calendar: Calendar

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        GeometryReader { proxy in
            let landscape = proxy.size.width > proxy.size.height
            let wide = landscape || horizontalSizeClass == .regular
            let compactType = dynamicTypeSize.isAccessibilitySize

            ScrollView {
                VStack(spacing: wide ? 18 : 14) {
                    header
                    if wide && !compactType {
                        HStack(alignment: .top, spacing: 28) {
                            yearlyBlock(ring: ringSize(in: proxy.size, wide: true))
                            dailyBlock(ring: ringSize(in: proxy.size, wide: true))
                        }
                    } else {
                        yearlyBlock(ring: ringSize(in: proxy.size, wide: false))
                        dailyBlock(ring: ringSize(in: proxy.size, wide: false))
                    }
                    remainingLines
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 20)
                .frame(maxWidth: 980)
                .frame(maxWidth: .infinity)
                .frame(minHeight: proxy.size.height, alignment: .center)
            }
        }
    }

    private var header: some View {
        VStack(spacing: 6) {
            Text("TimePro")
                .font(.title.weight(.bold))
                .minimumScaleFactor(0.7)
            Text(snapshot.date, format: Date.FormatStyle(date: .complete, time: .standard).locale(locale))
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.7)
                .accessibilityAddTraits(.updatesFrequently)
            Text("app.subtitle")
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }

    private func yearlyBlock(ring: CGFloat) -> some View {
        ringBlock(
            titleKey: "yearly.title",
            percent: snapshot.yearlyPercent,
            color: TimeProTheme.yearly,
            markers: true,
            accessibilityKey: "a11y.yearly",
            ring: ring
        )
    }

    private func dailyBlock(ring: CGFloat) -> some View {
        ringBlock(
            titleKey: "daily.title",
            percent: snapshot.dailyPercent,
            color: TimeProTheme.daily,
            markers: false,
            accessibilityKey: "a11y.daily",
            ring: ring
        )
    }

    private func ringBlock(
        titleKey: LocalizedStringKey,
        percent: Double,
        color: Color,
        markers: Bool,
        accessibilityKey: String,
        ring: CGFloat
    ) -> some View {
        VStack(spacing: 8) {
            Text(titleKey)
                .font(.headline)
                .minimumScaleFactor(0.7)
            ZStack {
                ProgressRingView(
                    progress: percent,
                    color: color,
                    track: TimeProTheme.track(for: colorScheme),
                    showsQuarterMarkers: markers
                )
                Text(PercentFormat.string(percent))
                    .font(.title2.weight(.bold))
                    .foregroundStyle(color)
                    .monospacedDigit()
                    .minimumScaleFactor(0.5)
                    .padding(.horizontal, 12)
            }
            .frame(width: ring, height: ring)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            Text(
                String(
                    format: String(localized: String.LocalizationValue(accessibilityKey)),
                    PercentFormat.string(percent)
                )
            )
        )
        .accessibilityAddTraits(.updatesFrequently)
    }

    private var remainingLines: some View {
        VStack(spacing: 4) {
            Text(
                String(
                    format: String(localized: "remaining.today"),
                    RemainingTimeFormat.today(snapshot.remainingToday, calendar: calendar, locale: locale)
                )
            )
            Text(
                String(
                    format: String(localized: "remaining.year"),
                    RemainingTimeFormat.year(snapshot.remainingYear, calendar: calendar, locale: locale)
                )
            )
        }
        .font(.subheadline)
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.top, 4)
        .accessibilityElement(children: .combine)
    }

    private func ringSize(in size: CGSize, wide: Bool) -> CGFloat {
        if wide {
            let byHeight = size.height * 0.42
            let byWidth = size.width * 0.32
            return min(260, max(120, min(byHeight, byWidth)))
        }
        let reserved: CGFloat = 250
        let available = max(120, (size.height - reserved) / 2)
        return min(220, min(size.width * 0.58, available))
    }
}

#Preview("Light") {
    ContentView()
        .preferredColorScheme(.light)
}

#Preview("Dark") {
    ContentView()
        .preferredColorScheme(.dark)
}
