import Foundation

enum Palette: String, CaseIterable, Identifiable, Sendable {
    case peach, lavender, mint, haze, butter
    var id: Self { self }

    var title: LocalizedStringResource {
        switch self {
        case .peach: "Peach"
        case .lavender: "Lavender"
        case .mint: "Mint"
        case .haze: "Misty Blue"
        case .butter: "Butter Yellow"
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

struct ClockSettings: Equatable, Sendable {
    var palette: Palette = .peach
    var finish: DialFinish = .solid

    init(palette: Palette = .peach, finish: DialFinish = .solid) {
        self.palette = palette
        self.finish = finish
    }

    var previewURL: URL? {
        var components = URLComponents()
        components.scheme = "linellaeclock"
        components.host = "preview"
        components.queryItems = [
            .init(name: "palette", value: palette.rawValue),
            .init(name: "finish", value: finish.rawValue)
        ]
        return components.url
    }

    init?(url: URL) {
        guard url.scheme == "linellaeclock", url.host == "preview",
              let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems,
              let color = items.first(where: { $0.name == "palette" })?.value,
              let material = items.first(where: { $0.name == "finish" })?.value,
              let palette = Palette(rawValue: color),
              let finish = DialFinish(rawValue: material) else { return nil }
        self.init(palette: palette, finish: finish)
    }
}

enum Hand: CaseIterable, Sendable {
    case hour, minute, second

    func degrees(at date: Date, in zone: TimeZone) -> Double {
        let localTime = date.timeIntervalSinceReferenceDate + Double(zone.secondsFromGMT(for: date))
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
