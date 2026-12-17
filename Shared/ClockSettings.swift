import Foundation

enum Palette: String, CaseIterable, Identifiable, Sendable {
    case peach, lavender, mint, haze, butter, monet
    var id: Self { self }

    var title: LocalizedStringResource {
        switch self {
        case .peach: "Peach"
        case .lavender: "Lavender"
        case .mint: "Mint"
        case .haze: "Misty Blue"
        case .butter: "Butter Yellow"
        case .monet: "Monet"
        }
    }
}

enum DialStyle: String, CaseIterable, Identifiable, Sendable {
    case scallop, numeral, day, clover
    var id: Self { self }

    var title: LocalizedStringResource {
        switch self {
        case .scallop: "Scallop"
        case .numeral: "Numeral"
        case .day: "Day"
        case .clover: "Clover"
        }
    }
}

enum HandStyle: String, CaseIterable, Identifiable, Sendable {
    case original, filled, outline
    var id: Self { self }

    var title: LocalizedStringResource {
        switch self {
        case .original: "Original"
        case .filled: "Filled"
        case .outline: "Outline"
        }
    }
}

enum DialFinish: String, CaseIterable, Identifiable, Sendable {
    case solid, translucent
    var id: Self { self }

    var title: LocalizedStringResource {
        switch self {
        case .solid: "Solid"
        case .translucent: "Translucent"
        }
    }
}

enum HandMotion: String, CaseIterable, Identifiable, Sendable {
    case tick, sweep
    var id: Self { self }

    var title: LocalizedStringResource {
        switch self {
        case .tick: "Tick"
        case .sweep: "Smooth"
        }
    }
}

enum DialPosition: String, CaseIterable, Identifiable, Sendable {
    case inner, middle, outer
    var id: Self { self }

    var title: LocalizedStringResource {
        switch self {
        case .inner: "Inside"
        case .middle: "Middle"
        case .outer: "Outside"
        }
    }

    struct Layout {
        let hourReach: CGFloat
        let minuteReach: CGFloat
        let dotRadius: CGFloat
        let dateRadius: CGFloat
    }

    // Reference units in the 494-point square. Leave space between the
    // rounded tip of the minute hand and the inward edge of the date.
    var layout: Layout {
        switch self {
        case .inner: .init(hourReach: 76, minuteReach: 110, dotRadius: 148, dateRadius: 150)
        case .middle: .init(hourReach: 76.5, minuteReach: 112, dotRadius: 190, dateRadius: 181)
        case .outer: .init(hourReach: 91, minuteReach: 137, dotRadius: 217, dateRadius: 214)
        }
    }
}

struct ClockSettings: Equatable, Sendable {
    var palette: Palette = .peach
    var finish: DialFinish = .solid
    var motion: HandMotion = .tick
    var position: DialPosition = .middle
    var seed: MonetSeed = .standard

    var dial: DialStyle = .scallop
    var outline = false
    var handStyle: HandStyle = .original

    var outlinedHour: Bool {
        handStyle == .outline || (handStyle == .original && dial == .day)
    }

    var outlinedMinute: Bool { handStyle == .outline }

    var usesRimGaps: Bool { dial == .scallop && outline && position == .middle }

    // Distances from the pivot to the hand tips (or seconds dot) in the 494-unit dial.
    func reach(of hand: Hand) -> CGFloat {
        if dial == .scallop {
            switch hand {
            case .hour: return position.layout.hourReach
            case .minute: return position.layout.minuteReach
            case .second: return position.layout.dotRadius
            }
        }
        switch hand {
        case .hour: return 76
        case .minute: return 127
        case .second: return 135
        }
    }

    var previewURL: URL? {
        var components = URLComponents()
        components.scheme = "linellaeclock"
        components.host = "preview"
        components.queryItems = [
            .init(name: "palette", value: palette.rawValue),
            .init(name: "finish", value: finish.rawValue),
            .init(name: "motion", value: motion.rawValue),
            .init(name: "position", value: position.rawValue),
            .init(name: "dial", value: dial.rawValue),
            .init(name: "outline", value: String(outline)),
            .init(name: "hands", value: handStyle.rawValue)
        ]
        if palette == .monet {
            components.queryItems?.append(.init(name: "seed", value: seed.hex))
        }
        return components.url
    }
}

extension ClockSettings {
    init?(url: URL) {
        guard url.scheme == "linellaeclock", url.host == "preview",
              let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems else { return nil }
        func value(_ name: String) -> String? {
            items.first { $0.name == name }?.value
        }
        guard let palette = value("palette").flatMap(Palette.init(rawValue:)),
              let finish = value("finish").flatMap(DialFinish.init(rawValue:)),
              let motion = HandMotion(rawValue: value("motion") ?? HandMotion.tick.rawValue),
              let position = DialPosition(rawValue: value("position") ?? DialPosition.middle.rawValue),
              let dial = DialStyle(rawValue: value("dial") ?? DialStyle.scallop.rawValue),
              let outline = Bool(value("outline") ?? "false"),
              let handStyle = HandStyle(rawValue: value("hands") ?? (outline ? "outline" : "original")),
              let seed = MonetSeed(hex: value("seed") ?? MonetSeed.standard.hex) else { return nil }
        self.init(palette: palette, finish: finish, motion: motion, position: position, seed: seed,
                  dial: dial, outline: outline, handStyle: handStyle)
    }
}

enum Hand: CaseIterable, Sendable {
    case hour, minute, second

    func degrees(at date: Date, in zone: TimeZone, motion: HandMotion = .sweep) -> Double {
        let time = date.timeIntervalSinceReferenceDate
        let localTime = (motion == .tick ? floor(time) : time) + Double(zone.secondsFromGMT(for: date))
        let period: Double = switch self {
        case .hour: 43_200
        case .minute: 3_600
        case .second: 60
        }
        let remainder = localTime.truncatingRemainder(dividingBy: period)
        return 360 * (remainder < 0 ? remainder + period : remainder) / period
    }
}

enum ClockCalendar {
    static func label(for date: Date, locale: Locale, zone: TimeZone) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        let style = Date.FormatStyle(locale: locale, calendar: calendar, timeZone: zone)
        let day = calendar.component(.day, from: date).formatted(.number.locale(locale))
        let weekday = date.formatted(style.weekday(.abbreviated))
        return "\(weekday) \(day)"
    }

    /// Pre-schedule local midnights so delayed WidgetKit refreshes don't leave yesterday's date.
    static func entries(from now: Date, calendar: Calendar) -> [Date] {
        let midnight = calendar.startOfDay(for: now)
        return [now] + (1...3).compactMap { offset in
            calendar.date(byAdding: .day, value: offset, to: midnight).map(calendar.startOfDay(for:))
        }
    }
}
