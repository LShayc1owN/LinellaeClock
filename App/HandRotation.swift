import SwiftUI

struct HandRotation: ViewModifier {
    let hand: Hand
    let date: Date
    let zone: TimeZone

    func body(content: Content) -> some View {
        content.rotationEffect(.degrees(hand.degrees(at: date, in: zone)))
    }
}
