import SwiftUI

/// Doughnut ring matching the web charts: 70% cutout, fill from 12 o'clock clockwise.
struct ProgressRingView: View {
    var progress: Double
    var color: Color
    var track: Color
    var showsQuarterMarkers: Bool = false

    private var clamped: Double {
        min(100, max(0, progress))
    }

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            // Cutout 70% means the hole radius is 0.70 of the outer radius,
            // so the stroke occupies the outer 30%.
            let lineWidth = side * 0.15
            let strokeRadius = (side - lineWidth) / 2

            ZStack {
                Circle()
                    .stroke(track, style: StrokeStyle(lineWidth: lineWidth, lineCap: .butt))
                    .frame(width: strokeRadius * 2, height: strokeRadius * 2)

                Circle()
                    .trim(from: 0, to: clamped / 100)
                    .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .butt))
                    .frame(width: strokeRadius * 2, height: strokeRadius * 2)
                    .rotationEffect(.degrees(-90))

                if showsQuarterMarkers {
                    QuarterMarkers(outerRadius: side / 2, innerRadius: side / 2 - lineWidth)
                        .stroke(TimeProTheme.marker, lineWidth: 2)
                }
            }
            .frame(width: side, height: side)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }
}

private struct QuarterMarkers: Shape {
    var outerRadius: CGFloat
    var innerRadius: CGFloat

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        var path = Path()

        for fraction in [0.0, 0.25, 0.5, 0.75] {
            let angle = (fraction * 360 - 90) * Double.pi / 180
            let dx = CGFloat(cos(angle))
            let dy = CGFloat(sin(angle))
            path.move(to: CGPoint(x: center.x + innerRadius * dx, y: center.y + innerRadius * dy))
            path.addLine(to: CGPoint(x: center.x + outerRadius * dx, y: center.y + outerRadius * dy))
        }
        return path
    }
}
