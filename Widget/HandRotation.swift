import SwiftUI
import ClockHandKit

struct HandRotation: ViewModifier {
    let hand: Hand
    let date: Date
    let zone: TimeZone
    let motion: HandMotion

    private var period: ClockHandPeriod {
        switch hand {
        case .hour: .hourHand
        case .minute: .minuteHand
        case .second: .secondHand
        }
    }

    func body(content: Content) -> some View {
        if hand == .second && motion == .tick {
            TickingSeconds(content: content, zone: zone)
        } else {
            content.clockHandRotationEffect(period: period, in: zone, anchor: .center)
        }
    }
}

/// WidgetKit runs the rotation in the widget host, independently of timeline reloads.
/// Each of the 60 windows shows one fixed angle. Mirroring the inner rotation
/// cancels the outer one, keeping the artwork still as its window passes the dial.
private struct TickingSeconds<Content: View>: View {
    let content: Content
    let zone: TimeZone

    var body: some View {
        GeometryReader { proxy in
            let side = proxy.size.width
            // At this radius a boundary crosses the dial in under 1/60 s.
            // Use offsets, not an off-centre anchor (ignored on some iOS versions).
            let radius = 640 * side
            let halfStep = Double.pi / 60
            let width = 2 * radius * sin(halfStep)
            let height = side + 2 * radius * (1 - cos(halfStep))
            ZStack {
                ForEach(0..<60) { second in
                    let angle = Double(second) * 6
                    let center = Angle.degrees(angle + 3)
                    content
                        .rotationEffect(.degrees(angle))
                        .offset(y: -radius)
                        .scaleEffect(x: -1, y: 1)
                        .clockHandRotationEffect(period: .secondHand, in: zone)
                        .scaleEffect(x: -1, y: 1)
                        .rotationEffect(center)
                        .offset(y: radius)
                        .frame(width: width, height: height)
                        .clipped()
                        .frame(width: side, height: side)
                        .offset(y: -radius)
                        .rotationEffect(-center)
                }
            }
            .clockHandRotationEffect(period: .secondHand, in: zone)
            .offset(y: radius)
        }
    }
}
