import SwiftUI
import Testing
@testable import LinellaeClock

struct DialTests {
    @Test(arguments: DialStyle.allCases, [false, true])
    func previewRoundTrip(dial: DialStyle, outline: Bool) throws {
        for position in DialPosition.allCases {
            for style in HandStyle.allCases {
                let settings = ClockSettings(palette: .monet, finish: .translucent, motion: .sweep,
                                             position: position, seed: MonetSeed(rgb: 0x718FB6),
                                             dial: dial, outline: outline, handStyle: style)
                let url = try #require(settings.previewURL)
                #expect(ClockSettings(url: url) == settings)
                #expect(settings.outlinedHour == (style == .outline || (style == .original && dial == .day)))
                #expect(settings.outlinedMinute == (style == .outline))
            }
        }
    }

    @Test func switchingOutlinePositionsPreservesTheOrbit() {
        var settings = ClockSettings(outline: true)
        for position in [DialPosition.outer, .middle, .inner, .middle, .outer, .middle] {
            settings.position = position
            #expect(settings.reach(of: .second) == position.layout.dotRadius)
            #expect(settings.usesRimGaps == (position == .middle))
        }
        settings.outline = false
        #expect(!settings.usesRimGaps)
        #expect(settings.reach(of: .second) == 190)
    }

    @Test func gapsFollowBothMarkers() {
        let rect = CGRect(x: 0, y: 0, width: 494, height: 494)
        let sectors = RimSectors(dateSpan: 160, dotDiameter: 45)
        for second in 0..<60 {
            let angle = Double(second) * 6
            let path = OpenScallop(sectors: sectors, degrees: angle).path(in: rect)
            let stroke = path.strokedPath(StrokeStyle(lineWidth: 6, lineCap: .round))
            func hitsRim(_ degrees: Double) -> Bool {
                let a = degrees * .pi / 180
                return (170...188).contains { r in
                    stroke.contains(CGPoint(x: 247 + Double(r) * sin(a), y: 247 - Double(r) * cos(a)))
                }
            }
            #expect(!hitsRim(angle))
            #expect(!hitsRim(angle + 180))
            #expect(hitsRim(angle + 90))
            #expect(hitsRim(angle - 90))
        }
    }

    @Test func numeralStrokesAndCounters() {
        let path = HourNumerals().path(in: CGRect(x: 0, y: 0, width: 371, height: 371))
        // Check the terminals of 12, 3, 6 and 9, including both diagonal tails.
        for point in [CGPoint(x: 123, y: 61), CGPoint(x: 247, y: 132), CGPoint(x: 297, y: 190),
                      CGPoint(x: 199, y: 260), CGPoint(x: 51, y: 228)] {
            #expect(path.contains(point, eoFill: true))
        }
        #expect(!path.contains(CGPoint(x: 64, y: 173), eoFill: true))
        #expect(!path.contains(CGPoint(x: 186, y: 315), eoFill: true))
    }

    @Test func existingLinksKeepFilledScallop() throws {
        let base = "linellaeclock://preview?palette=haze&finish=solid"
        let url = try #require(URL(string: base))
        #expect(ClockSettings(url: url) == ClockSettings(palette: .haze))
        for query in ["&dial=unknown", "&outline=unknown", "&hands=unknown"] {
            let invalid = try #require(URL(string: base + query))
            #expect(ClockSettings(url: invalid) == nil)
        }
    }
}
