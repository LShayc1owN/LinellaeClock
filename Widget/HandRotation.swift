import SwiftUI
import ClockHandKit

struct HandRotation: ViewModifier {
    let hand: Hand
    let date: Date
    let zone: TimeZone

    private var period: ClockHandPeriod {
        switch hand {
        case .hour: .hourHand
        case .minute: .minuteHand
        case .second: .secondHand
        }
    }

    func body(content: Content) -> some View {
        content.clockHandRotationEffect(period: period, in: zone, anchor: .center)
    }
}
