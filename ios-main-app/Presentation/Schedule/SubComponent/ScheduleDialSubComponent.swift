//
//  ScheduleDialSubComponent.swift
//  ios-main-app
//

import SwiftUI

/// A 24-hour dial with noon at the top and midnight at the bottom.
///
/// Each enabled schedule is an arc from its start to its finish, with a knob
/// at the start; the upcoming one's knob is coral. Arcs share one gradient,
/// peach at the top of the dial to periwinkle at the bottom, so daytime
/// rituals read warm and night ones cool. The needle points at the current
/// time with the mascot at its pivot.
///
/// Laid out at the design's 328 pt and scaled down on narrower screens.
struct ScheduleDialSubComponent: View {
    var schedules: [Schedule]
    /// Gets the coral knob.
    var upcomingID: Schedule.ID?
    /// The time the needle shows. Previews pass a fixed time.
    var now: Date?
    var onScheduleTapped: (Schedule.ID) -> Void

    /// The design's dial size; every measurement below is at this size.
    private static let designSize: CGFloat = 328
    private static let ringWidth: CGFloat = 20.34
    /// The ring's centre line.
    private static let ringRadius: CGFloat = (designSize - ringWidth) / 2
    private static let iconRadius: CGFloat = 92

    var body: some View {
        TimelineView(.everyMinute) { context in
            let time = now ?? context.date
            dial(time: time)
        }
        .aspectRatio(1, contentMode: .fit)
        .frame(maxWidth: Self.designSize)
    }

    private func dial(time: Date) -> some View {
        GeometryReader { proxy in
            let scale = min(proxy.size.width, proxy.size.height) / Self.designSize

            ZStack {
                track
                ForEach(enabled) { schedule in
                    arc(for: schedule)
                }
                icons
                needle(time: time)
                ForEach(enabled) { schedule in
                    knob(for: schedule)
                }
            }
            .frame(width: Self.designSize, height: Self.designSize)
            .scaleEffect(scale)
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Daily schedule dial")
    }

    private var enabled: [Schedule] {
        schedules.filter(\.isEnabled)
    }

    // MARK: - Layers

    private var track: some View {
        Circle()
            .stroke(ScheduleColor.dialTrack, lineWidth: Self.ringWidth)
            .frame(width: Self.ringRadius * 2, height: Self.ringRadius * 2)
            .allowsHitTesting(false)
    }

    private func arc(for schedule: Schedule) -> some View {
        let shape = DialArcShape(
            start: Self.fraction(of: schedule.startTime),
            end: Self.fraction(of: schedule.startTime)
                + ScheduleFormatter.calculateDuration(from: schedule.startTime, to: schedule.finishTime) / 86_400,
            radius: Self.ringRadius
        )
        let style = StrokeStyle(lineWidth: Self.ringWidth, lineCap: .round)

        return shape
            .stroke(Self.arcGradient, style: style)
            .contentShape(shape.stroke(style: style))
            .onTapGesture { onScheduleTapped(schedule.id) }
            .accessibilityElement()
            .accessibilityLabel(schedule.name)
            .accessibilityValue("\(ScheduleFormatter.time(schedule.startTime)) to \(ScheduleFormatter.time(schedule.finishTime))")
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { onScheduleTapped(schedule.id) }
    }

    private func knob(for schedule: Schedule) -> some View {
        let isUpcoming = schedule.id == upcomingID

        return Circle()
            .fill(ScheduleColor.textDefault)
            .stroke(isUpcoming ? ScheduleColor.knobUpcoming : ScheduleColor.accent, lineWidth: 6)
            .frame(width: 24, height: 24)
            .frame(width: 44, height: 44)
            .contentShape(.circle)
            .offset(Self.offset(for: Self.fraction(of: schedule.startTime), radius: Self.ringRadius))
            .onTapGesture { onScheduleTapped(schedule.id) }
            .accessibilityHidden(true)
    }

    private var icons: some View {
        ZStack {
            Image(.scheduleDialSun)
                .offset(y: -Self.iconRadius)
            Image(.scheduleDialSunset)
                .offset(x: Self.iconRadius)
            Image(.scheduleDialMoon)
                .offset(y: Self.iconRadius)
            Image(.scheduleDialSunrise)
                .offset(x: -Self.iconRadius)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// The needle and mascot share an 83.4 × 82.2 artboard whose pivot, the
    /// mascot's centre, sits at (73.39, 74.18); the needle points up-left
    /// (225°) as drawn. The needle turns about the pivot; the mascot stays
    /// upright.
    private func needle(time: Date) -> some View {
        let size = CGSize(width: 83.4024, height: 82.209)
        let pivot = UnitPoint(x: 73.39 / size.width, y: 74.18 / size.height)
        let toCentre = CGSize(
            width: size.width / 2 - 73.39,
            height: size.height / 2 - 74.18
        )
        let angle = Angle.degrees(Self.degrees(for: Self.fraction(of: time)) - 225)

        return ZStack {
            Image(.scheduleNeedle)
                .frame(width: size.width, height: size.height)
                .rotationEffect(angle, anchor: pivot)
                .offset(toCentre)
            Image(.scheduleNeedleMascot)
                .frame(width: size.width, height: size.height)
                .offset(toCentre)
        }
        .animation(.smooth, value: angle)
        .allowsHitTesting(false)
        .accessibilityElement()
        .accessibilityLabel("Now")
        .accessibilityValue(ScheduleFormatter.time(time))
    }

    // MARK: - Geometry

    /// Peach at the top of the dial to periwinkle at the bottom.
    private static let arcGradient = LinearGradient(
        colors: [ScheduleColor.arcWarm, ScheduleColor.accent],
        startPoint: .top,
        endPoint: .bottom
    )

    /// How far through the day `date` is, from 0 at midnight.
    static func fraction(of date: Date) -> Double {
        let parts = Calendar.current.dateComponents([.hour, .minute, .second], from: date)
        let seconds = (parts.hour ?? 0) * 3600 + (parts.minute ?? 0) * 60 + (parts.second ?? 0)
        return Double(seconds) / 86_400
    }

    /// Screen angle for a day fraction, clockwise from 3 o'clock: midnight
    /// at the bottom (90°), noon at the top (270°).
    static func degrees(for fraction: Double) -> Double {
        90 + fraction * 360
    }

    private static func offset(for fraction: Double, radius: CGFloat) -> CGSize {
        let radians = Angle.degrees(degrees(for: fraction)).radians
        return CGSize(width: radius * cos(radians), height: radius * sin(radians))
    }
}

/// A clockwise arc of the dial between two day fractions; `end` may pass 1
/// for schedules that run past midnight.
private struct DialArcShape: Shape {
    var start: Double
    var end: Double
    var radius: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addArc(
            center: CGPoint(x: rect.midX, y: rect.midY),
            radius: radius,
            startAngle: .degrees(ScheduleDialSubComponent.degrees(for: start)),
            endAngle: .degrees(ScheduleDialSubComponent.degrees(for: end)),
            clockwise: false
        )
        return path
    }
}

/// The lamp light at the top of Daily Rituals: a soft beam from the
/// Dynamic Island down past the dial, traced from the design at 402 pt wide.
struct ScheduleLampGlow: View {
    var body: some View {
        Canvas { context, size in
            let scale = size.width / 402
            context.scaleBy(x: scale, y: scale)
            let glow = ScheduleColor.glow

            context.drawLayer { layer in
                layer.addFilter(.blur(radius: 25))
                layer.opacity = 0.3
                var beam = Path()
                beam.move(to: CGPoint(x: 164.5, y: 1))
                beam.addLine(to: CGPoint(x: 241.5, y: 1))
                beam.addLine(to: CGPoint(x: 404, y: 497))
                beam.addLine(to: CGPoint(x: 1, y: 497))
                beam.closeSubpath()
                layer.fill(
                    beam,
                    with: .linearGradient(
                        Gradient(stops: [
                            .init(color: glow, location: 0),
                            .init(color: glow.opacity(0.5), location: 0.5),
                            .init(color: glow.opacity(0.25), location: 0.75),
                            .init(color: glow.opacity(0), location: 1)
                        ]),
                        startPoint: CGPoint(x: 202.5, y: 1),
                        endPoint: CGPoint(x: 202.5, y: 497)
                    )
                )
            }

            context.drawLayer { layer in
                layer.addFilter(.blur(radius: 12.5))
                drawEllipse(in: &layer, center: CGPoint(x: 203, y: 34), radii: CGSize(width: 86, height: 34), color: glow)
            }

            context.drawLayer { layer in
                layer.addFilter(.blur(radius: 25))
                layer.opacity = 0.25
                drawEllipse(in: &layer, center: CGPoint(x: 203, y: 52), radii: CGSize(width: 250, height: 197), color: glow)
            }
        }
        .frame(height: 520)
        .frame(maxHeight: .infinity, alignment: .top)
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// An ellipse filled from 75% glow at its centre to 10% at its edge.
    /// Drawn as a circle squashed vertically, so the radial gradient follows
    /// the ellipse's shape.
    private func drawEllipse(in context: inout GraphicsContext, center: CGPoint, radii: CGSize, color: Color) {
        var squashed = context
        squashed.translateBy(x: center.x, y: center.y)
        squashed.scaleBy(x: 1, y: radii.height / radii.width)
        squashed.fill(
            Path(ellipseIn: CGRect(x: -radii.width, y: -radii.width, width: radii.width * 2, height: radii.width * 2)),
            with: .radialGradient(
                Gradient(colors: [color.opacity(0.75), color.opacity(0.1)]),
                center: .zero,
                startRadius: 0,
                endRadius: radii.width
            )
        )
    }
}

#if DEBUG
#Preview("Dial") {
    ZStack(alignment: .top) {
        ScheduleBackground()
        ScheduleLampGlow()
        ScheduleDialSubComponent(
            schedules: SchedulePreviewData.schedules,
            upcomingID: SchedulePreviewData.schedules[0].id,
            now: SchedulePreviewData.time(9, 41),
            onScheduleTapped: { _ in }
        )
        .padding(.horizontal, 37)
        .padding(.top, 148)
    }
    .environment(\.colorScheme, .dark)
}
#endif
