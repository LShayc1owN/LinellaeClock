import Foundation
import Testing
@testable import LinellaeClock

struct ClockTests {
    @Test func defaultAndAllPreviewLinks() throws {
        #expect(ClockSettings().palette == .peach)
        #expect(ClockSettings().finish == .solid)
        #expect(ClockSettings().motion == .tick)
        #expect(ClockSettings().position == .middle)
        #expect(Palette.allCases.contains(.monet))
        for palette in Palette.allCases {
            for finish in DialFinish.allCases {
                for motion in HandMotion.allCases {
                    for position in DialPosition.allCases {
                        let settings = ClockSettings(palette: palette, finish: finish, motion: motion,
                                                     position: position, seed: palette == .monet ? MonetSeed(rgb: 0x008A7F) : .standard)
                        let url = try #require(settings.previewURL)
                        #expect(ClockSettings(url: url) == settings)
                    }
                }
            }
        }
    }

    @Test func motionAndOrbitLinks() throws {
        let base = "linellaeclock://preview?palette=mint&finish=solid"
        let url = try #require(URL(string: base))
        #expect(ClockSettings(url: url) == ClockSettings(palette: .mint))
        for badValue in ["motion=invalid", "position=invalid", "seed=12ab", "seed=GGFF22"] {
            let invalid = try #require(URL(string: base + "&" + badValue))
            #expect(ClockSettings(url: invalid) == nil)
        }
    }

    @Test func positionsLeaveClearance() {
        let middle = DialPosition.middle.layout
        #expect(middle.dotRadius == 190 && middle.dateRadius == 181)
        #expect(middle.hourReach == 76.5 && middle.minuteReach == 112)
        let inner = DialPosition.inner.layout
        let outer = DialPosition.outer.layout
        #expect(inner.dotRadius + 17.5 < 173)
        #expect(inner.minuteReach + 15.5 < inner.dateRadius - 17.5)
        #expect(outer.dateRadius - 22 > 184.5)
        #expect(outer.dotRadius + 22.5 < 247)
    }

    @Test func ticksAreAlignedWithWholeSeconds() {
        for hand in Hand.allCases {
            for second in [-1.0, 0.0, 59.0, 3599.0, 43_199.0] {
                let instant = Date(timeIntervalSinceReferenceDate: second)
                let later = instant.addingTimeInterval(0.875)
                #expect(hand.degrees(at: instant, in: .gmt, motion: .tick) ==
                        hand.degrees(at: later, in: .gmt, motion: .tick))
                #expect(hand.degrees(at: instant, in: .gmt, motion: .sweep) !=
                        hand.degrees(at: later, in: .gmt, motion: .sweep))
            }
        }
        #expect(Hand.second.degrees(at: Date(timeIntervalSinceReferenceDate: 59.999), in: .gmt, motion: .tick) == 354)
        #expect(Hand.second.degrees(at: Date(timeIntervalSinceReferenceDate: 60), in: .gmt, motion: .tick) == 0)
    }

    @Test(arguments: ["linellaeclock://preview", "linellaeclock://other?palette=mint&finish=solid",
                      "https://preview?palette=mint&finish=solid", "linellaeclock://preview?palette=x&finish=solid"])
    func invalidPreviewsAreIgnored(_ link: String) throws {
        let url = try #require(URL(string: link))
        #expect(ClockSettings(url: url) == nil)
    }

    @Test func localDateLabels() throws {
        let date = try Date("2026-12-16T16:05:00Z", strategy: .iso8601)
        let china = try #require(TimeZone(identifier: "Asia/Shanghai"))
        let chinese = Locale(identifier: "zh_Hans_CN")
        #expect(ClockCalendar.label(for: date, locale: chinese, zone: .gmt) == "周三 16")
        #expect(ClockCalendar.label(for: date, locale: chinese, zone: china) == "周四 17")
        #expect(ClockCalendar.label(for: date, locale: Locale(identifier: "en_US"), zone: .gmt) == "Wed 16")
    }

    @Test func anglesIncludeSubsecondsAndLocalOffset() throws {
        let instant = Date(timeIntervalSinceReferenceDate: 3 * 3600 + 15 * 60 + 30.5)
        let offset = try #require(TimeZone(secondsFromGMT: 19_800))
        #expect(Hand.second.degrees(at: instant, in: .gmt) == 183)
        #expect(abs(Hand.minute.degrees(at: instant, in: .gmt) - 93.05) < 0.0001)
        #expect(abs(Hand.hour.degrees(at: instant, in: .gmt) - 97.754167) < 0.0001)
        #expect(abs(Hand.hour.degrees(at: instant, in: offset) - 262.754167) < 0.0001)
        #expect(abs(Hand.minute.degrees(at: instant, in: offset) - 273.05) < 0.0001)
        for hand in Hand.allCases {
            #expect(hand.degrees(at: Date(timeIntervalSinceReferenceDate: 43_200), in: .gmt) == 0)
        }
    }

    @Test func midnightAcrossDaylightSaving() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "America/Los_Angeles"))
        for (timestamp, dayLength) in [("2026-03-08T07:58:00Z", 23), ("2026-11-01T06:58:00Z", 25)] {
            let start = try Date(timestamp, strategy: .iso8601)
            let entries = ClockCalendar.entries(from: start, calendar: calendar)
            try #require(entries.count == 4)
            #expect(entries.first == start)
            #expect(entries[1].timeIntervalSince(start) == 120)
            #expect(entries[2].timeIntervalSince(entries[1]) == Double(dayLength * 3600))
            #expect(entries.dropFirst().allSatisfy { calendar.startOfDay(for: $0) == $0 })
        }
    }
}
