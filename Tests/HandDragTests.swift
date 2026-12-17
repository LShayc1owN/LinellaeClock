import Foundation
import Testing
@testable import LinellaeClock

struct HandDragTests {
    // The three hands are well separated at 03:30:45.
    let date = Date(timeIntervalSinceReferenceDate: 3 * 3600 + 30 * 60 + 45.75)

    private func point(_ degrees: Double, radius: CGFloat, side: CGFloat = 247) -> CGPoint {
        let angle = degrees * .pi / 180
        return CGPoint(x: side / 2 + radius * sin(angle), y: side / 2 - radius * cos(angle))
    }

    @Test(arguments: DialStyle.allCases, DialPosition.allCases)
    func picksEachHandAndKeepsIt(dial: DialStyle, position: DialPosition) {
        for motion in HandMotion.allCases {
            let settings = ClockSettings(motion: motion, position: position, dial: dial, outline: true)
            for hand in Hand.allCases {
                let live = hand.degrees(at: date, in: .gmt, motion: motion)
                let start = point(live, radius: settings.reach(of: hand) / 2)
                var drag = HandDrag(start: start, side: 247, settings: settings, date: date, zone: .gmt)
                #expect(drag.hand == hand)
                drag.move(to: point(live + 90, radius: 120))
                #expect(drag.hand == hand)
                #expect(abs(drag.offset(from: live) - 90) < 0.001)
            }
        }
    }

    @Test func noPhantomShaftOrPivotGrab() {
        for start in [point(0, radius: 0), point(270, radius: 42), point(0, radius: 95)] {
            var drag = HandDrag(start: start, side: 247, settings: .init(), date: date, zone: .gmt)
            drag.move(to: point(270, radius: 95))
            #expect(drag.hand == nil)
        }
    }

    @Test func dragPastMidnightAndThroughCenter() {
        let before = Date(timeIntervalSinceReferenceDate: -1)
        var drag = HandDrag(start: point(356, radius: 95), side: 247, settings: .init(), date: before, zone: .gmt)
        #expect(drag.hand == .second)
        // The finger started two degrees to the right of the dot.
        drag.move(to: point(6, radius: 95))
        #expect(abs(drag.offset(from: 354) - 10) < 0.001)
        drag.move(to: point(0, radius: 0))
        #expect(abs(drag.offset(from: 0) - 4) < 0.001)
        let now = Hand.second.degrees(at: before.addingTimeInterval(3), in: .gmt, motion: .tick)
        #expect(abs(drag.offset(from: now) + 8) < 0.001)
        for angle in stride(from: 0.0, through: 1080.0, by: 10) {
            drag.move(to: point(angle, radius: 80))
            #expect(abs(drag.offset(from: now)) <= 180)
        }
    }
}
