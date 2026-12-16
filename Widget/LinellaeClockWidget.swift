import AppIntents
import SwiftUI
import WidgetKit

extension Palette: AppEnum {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Color"
    static let caseDisplayRepresentations: [Palette: DisplayRepresentation] = [
        .peach: "Peach", .lavender: "Lavender", .mint: "Mint",
        .haze: "Misty Blue", .butter: "Butter Yellow", .monet: "Monet"
    ]
}

extension DialStyle: AppEnum {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Dial"
    static let caseDisplayRepresentations: [DialStyle: DisplayRepresentation] = [
        .scallop: "Scallop", .numeral: "Numeral", .day: "Day", .clover: "Clover"
    ]
}

extension HandStyle: AppEnum {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Hands"
    static let caseDisplayRepresentations: [HandStyle: DisplayRepresentation] = [
        .original: "Original", .filled: "Filled", .outline: "Outline"
    ]
}

extension DialFinish: AppEnum {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Finish"
    static let caseDisplayRepresentations: [DialFinish: DisplayRepresentation] = [
        .solid: "Solid", .translucent: "Translucent"
    ]
}

extension HandMotion: AppEnum {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Hand motion"
    static let caseDisplayRepresentations: [HandMotion: DisplayRepresentation] = [
        .tick: "Tick", .sweep: "Smooth"
    ]
}

extension DialPosition: AppEnum {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Hands and date"
    static let caseDisplayRepresentations: [DialPosition: DisplayRepresentation] = [
        .inner: "Inside", .middle: "Middle", .outer: "Outside"
    ]
}

struct ClockIntent: WidgetConfigurationIntent {
    static let title: LocalizedStringResource = "LinellaeClock"

    @Parameter(title: "Dial", default: .scallop)
    var dial: DialStyle
    @Parameter(title: "Outline dial", default: false)
    var outline: Bool
    @Parameter(title: "Hands", default: .original)
    var handStyle: HandStyle
    @Parameter(title: "Color", default: .peach)
    var palette: Palette
    @Parameter(title: "Monet hex color")
    var hex: String?
    @Parameter(title: "Finish", default: .solid)
    var finish: DialFinish
    @Parameter(title: "Hand motion", default: .tick)
    var motion: HandMotion
    @Parameter(title: "Hands and date", default: .middle)
    var position: DialPosition

    static var parameterSummary: some ParameterSummary {
        When(\.$dial, .equalTo, DialStyle.scallop) {
            When(\.$palette, .equalTo, Palette.monet) {
                Summary {
                    \.$dial
                    \.$outline
                    \.$handStyle
                    \.$palette
                    \.$hex
                    \.$finish
                    \.$motion
                    \.$position
                }
            } otherwise: {
                Summary {
                    \.$dial
                    \.$outline
                    \.$handStyle
                    \.$palette
                    \.$finish
                    \.$motion
                    \.$position
                }
            }
        } otherwise: {
            When(\.$palette, .equalTo, Palette.monet) {
                Summary {
                    \.$dial
                    \.$outline
                    \.$handStyle
                    \.$palette
                    \.$hex
                    \.$finish
                    \.$motion
                }
            } otherwise: {
                Summary {
                    \.$dial
                    \.$outline
                    \.$handStyle
                    \.$palette
                    \.$finish
                    \.$motion
                }
            }
        }
    }

    var settings: ClockSettings {
        ClockSettings(palette: palette, finish: finish, motion: motion, position: position,
                      seed: palette == .monet ? hex.flatMap(MonetSeed.init(hex:)) ?? .standard : .standard,
                      dial: dial, outline: outline, handStyle: handStyle)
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
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let label = ClockCalendar.label(for: entry.date, locale: locale, zone: zone)
        ClockFace(settings: entry.settings, colors: entry.settings.colors(dark: scheme == .dark),
                  date: entry.date, zone: zone, dateLabel: label,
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
        .description("Choose a clock face, color and hand motion.")
        .supportedFamilies([.systemSmall])
        .contentMarginsDisabled()
    }
}
