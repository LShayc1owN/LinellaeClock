import Foundation

/// A miss is kept until touch-up, so a moving hand can't pick up a stationary finger.
struct HandDrag: Equatable {
    private static let pivotRadius: CGFloat = 10
    let hand: Hand?
    private let center: CGPoint
    private let grabOffset: Double
    private var degrees: Double

    init(start: CGPoint, side: CGFloat, settings: ClockSettings, date: Date, zone: TimeZone) {
        center = CGPoint(x: side / 2, y: side / 2)
        let dx = start.x - center.x
        let dy = start.y - center.y
        let radius = hypot(dx, dy)
        let bearing = atan2(dx, -dy)
        var closest: Hand?
        var bestDistance = min(22, side * 0.09)
        var angle = 0.0
        if radius > Self.pivotRadius {
            for candidate in Hand.allCases {
                let live = candidate.degrees(at: date, in: zone, motion: settings.motion)
                let difference = bearing - live * .pi / 180
                let reach = settings.reach(of: candidate) * side / 494
                // Project onto the actual shaft. Only the dot is touchable on the seconds orbit.
                let dot = candidate == .second && settings.dial == .scallop
                let along = radius * cos(difference)
                guard along > 0 else { continue }
                let nearest = dot ? reach : min(reach, along)
                let distance = hypot(radius * sin(difference), along - nearest)
                if distance < bestDistance {
                    closest = candidate
                    bestDistance = distance
                    angle = live
                }
            }
        }
        hand = closest
        degrees = angle
        grabOffset = angle - bearing * 180 / .pi
    }

    mutating func move(to point: CGPoint) {
        let dx = point.x - center.x
        let dy = point.y - center.y
        guard hand != nil, hypot(dx, dy) > Self.pivotRadius else { return }
        degrees = atan2(dx, -dy) * 180 / .pi + grabOffset
    }

    /// Animate just the deviation from live time, always by at most half a turn.
    func offset(from live: Double) -> Double {
        (degrees - live).remainder(dividingBy: 360)
    }
}
