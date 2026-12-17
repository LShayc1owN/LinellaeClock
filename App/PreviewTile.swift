import SwiftUI

struct PreviewTile: View {
    let settings: ClockSettings
    let colors: DialColors
    @Environment(\.colorScheme) private var scheme
    @Environment(\.timeZone) private var zone
    @Environment(\.locale) private var locale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            let tile = RoundedRectangle(cornerRadius: side * 0.225, style: .continuous)
            // The app has no wallpaper access. A soft multicolor backdrop makes both finishes visible.
            LinearGradient(colors: [colors.minute, colors.face, colors.hour],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            .overlay {
                RadialGradient(colors: [Color(rgb: 0xA6C8EA), Color(rgb: 0x9CC4EE).opacity(0)],
                               center: .topTrailing, startRadius: 0, endRadius: side * 0.88)
                RadialGradient(colors: [Color(rgb: 0xFFDB9A), Color(rgb: 0xFFDC9C).opacity(0)],
                               center: .bottomLeading, startRadius: 0, endRadius: side * 0.82)
            }
            .overlay(scheme == .dark ? Color.black.opacity(0.4) : Color.white.opacity(0.18))
            .clipShape(tile)
            .overlay { tile.strokeBorder(.white.opacity(0.36), lineWidth: 1) }
            .shadow(color: colors.hour.opacity(0.15), radius: 22, y: 11)
            .overlay {
                // Date formatting is independent of frame cadence.
                let start = Date(timeIntervalSinceReferenceDate: floor(Date.now.timeIntervalSinceReferenceDate))
                TimelineView(.periodic(from: start, by: 1)) { tick in
                    let label = ClockCalendar.label(for: tick.date, locale: locale, zone: zone)
                    Group {
                        if settings.motion == .sweep && !reduceMotion {
                            TimelineView(.animation(minimumInterval: 1.0 / 30)) { frame in
                                ClockFace(settings: settings, colors: colors, date: frame.date,
                                          zone: zone, dateLabel: label)
                            }
                        } else {
                            ClockFace(settings: settings, colors: colors, date: tick.date,
                                      zone: zone, dateLabel: label)
                        }
                    }
                    .accessibilityValue(Text(tick.date, style: .time))
                }
                .modifier(PreviewHandGesture(side: side, settings: settings))
            }
        }
        .aspectRatio(1, contentMode: .fit)
    }
}

private struct PreviewHandGesture: ViewModifier {
    let side: CGFloat
    let settings: ClockSettings
    @Environment(\.timeZone) private var zone
    @GestureState private var drag: HandDrag?

    func body(content: Content) -> some View {
        content
            .environment(\.previewDrag, drag)
            .contentShape(Circle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .updating($drag) { value, state, transaction in
                        transaction.disablesAnimations = true
                        if state == nil {
                            state = HandDrag(start: value.startLocation, side: side, settings: settings,
                                             date: .now, zone: zone)
                        }
                        state?.move(to: value.location)
                    }
            )
            .sensoryFeedback(.impact(weight: .light), trigger: drag?.hand) { _, hand in hand != nil }
            .accessibilityIdentifier("preview.clock")
    }
}
