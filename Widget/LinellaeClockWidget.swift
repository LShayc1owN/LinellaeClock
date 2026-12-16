import AppIntents
import SwiftUI
import WidgetKit

extension Palette: AppEnum {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Color"
    static let caseDisplayRepresentations: [Palette: DisplayRepresentation] = [
        .peach: "Peach", .lavender: "Lavender", .mint: "Mint",
        .haze: "Misty Blue", .butter: "Butter Yellow"
    ]
}

extension DialFinish: AppEnum {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Finish"
    static let caseDisplayRepresentations: [DialFinish: DisplayRepresentation] = [
        .solid: "Solid", .translucent: "Translucent"
    ]
}

struct ClockIntent: WidgetConfigurationIntent {
    static let title: LocalizedStringResource = "LinellaeClock"

    @Parameter(title: "Color", default: .peach)
    var palette: Palette
    @Parameter(title: "Finish", default: .solid)
    var finish: DialFinish

    var settings: ClockSettings {
        ClockSettings(palette: palette, finish: finish)
    }
}

struct ClockEntry: TimelineEntry {
    let date: Date
    let settings: ClockSettings
}

struct ClockProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> ClockEntry {
        ClockEntry(date: .now, settings: .init())
    }

    func snapshot(for configuration: ClockIntent, in context: Context) async -> ClockEntry {
        ClockEntry(date: .now, settings: configuration.settings)
    }

    func timeline(for configuration: ClockIntent, in context: Context) async -> Timeline<ClockEntry> {
        let dates = ClockCalendar.entries(from: .now, calendar: .current)
        let entries = dates.map { ClockEntry(date: $0, settings: configuration.settings) }
        return Timeline(entries: entries, policy: .atEnd)
    }
}

struct WidgetFace: View {
    let entry: ClockEntry
    @Environment(\.widgetRenderingMode) private var mode
    @Environment(\.locale) private var locale
    @Environment(\.timeZone) private var zone

    var body: some View {
        let label = ClockCalendar.label(for: entry.date, locale: locale, zone: zone)
        ClockFace(settings: entry.settings, date: entry.date, zone: zone, dateLabel: label,
                  accented: mode != .fullColor)
            .containerBackground(.clear, for: .widget)
            .widgetURL(entry.settings.previewURL)
    }
}

@main
struct LinellaeClockWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "LinellaeClock", intent: ClockIntent.self,
                               provider: ClockProvider()) { entry in
            WidgetFace(entry: entry)
        }
        .configurationDisplayName("LinellaeClock")
        .description("Watch the date circle the dial with the seconds.")
        .supportedFamilies([.systemSmall])
        .contentMarginsDisabled()
    }
}
