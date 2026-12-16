import SwiftUI

struct HandRotation: ViewModifier {
    let hand: Hand
    let date: Date
    let zone: TimeZone
    let motion: HandMotion

    func body(content: Content) -> some View {
        content.rotationEffect(.degrees(hand.degrees(at: date, in: zone, motion: motion)))
    }
}
