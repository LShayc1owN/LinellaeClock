import Foundation
import Testing
@testable import LinellaeClock

struct ClockTests {
    @Test func defaultAndAllPreviewLinks() throws {
        #expect(ClockSettings().palette == .peach)
        #expect(ClockSettings().finish == .solid)
        #expect(Palette.allCases.count * DialFinish.allCases.count == 10)
        for palette in Palette.allCases {
            for finish in DialFinish.allCases {
                let settings = ClockSettings(palette: palette, finish: finish)
                let url = try #require(settings.previewURL)
                #expect(ClockSettings(url: url) == settings)
            }
        }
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
