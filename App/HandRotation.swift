import SwiftUI

extension EnvironmentValues {
    @Entry var previewDrag: HandDrag?
}

struct HandRotation: ViewModifier {
    let hand: Hand
    let date: Date
    let zone: TimeZone
    let motion: HandMotion
    let rim: ScallopRim?
    @Environment(\.previewDrag) private var drag
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        let live = hand.degrees(at: date, in: zone, motion: motion)
        let held = drag?.hand == hand
        let offset = held ? (drag?.offset(from: live) ?? 0) : 0
        content
            .modifier(PreviewRotation(live: live, offset: offset, rim: rim))
            .animation(held || reduceMotion ? nil : .spring(duration: 0.55, bounce: 0.34), value: held)
    }
}

/// Only the offset springs back. The live angle can pass twelve or advance
/// mid-bounce without restarting the animation or separating the rim gaps.
private struct PreviewRotation: ViewModifier, Animatable {
    let live: Double
    var offset: Double
    let rim: ScallopRim?

    nonisolated var animatableData: Double {
        get { offset }
        set { offset = newValue }
    }

    func body(content: Content) -> some View {
        content
            .rotationEffect(.degrees(live + offset))
            .background { rim?.at(live + offset) }
    }
}
