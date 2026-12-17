import SwiftUI
import WidgetKit

/// One crest per hour, with shallow valleys halfway between hours.
struct ScallopShape: Shape {
    func path(in rect: CGRect) -> Path {
        let scale = min(rect.width, rect.height) / 369
        let step = Double.pi / 12
        func point(_ index: Int, tangent: CGFloat = 0) -> CGPoint {
            let angle = Double(index) * step
            let r = index.isMultiple(of: 2) ? 184.5 : 173.0
            return CGPoint(x: rect.midX + (sin(angle) * r + cos(angle) * tangent) * scale,
                           y: rect.midY - (cos(angle) * r - sin(angle) * tangent) * scale)
        }
        var path = Path()
        path.move(to: point(0))
        for i in 0..<24 {
            let crest = i.isMultiple(of: 2)
            path.addCurve(to: point(i + 1),
                          control1: point(i, tangent: crest ? 13 : 9),
                          control2: point(i + 1, tangent: crest ? -9 : -13))
        }
        path.closeSubpath()
        return path
    }
}

private struct DialDate: View {
    let scale: CGFloat
    let radius: CGFloat
    let fontSize: CGFloat
    let span: CGFloat
    private let glyphs: [Glyph]

    private struct Glyph: Identifiable {
        let id: Int
        let text: String
        let angle: Angle
    }

    // Measure at the reference size so the arc stays identical at every widget size.
    init(label: String, scale: CGFloat, radius: CGFloat, fontSize: CGFloat) {
        self.scale = scale
        self.radius = radius
        self.fontSize = fontSize
        let font = UIFont.systemFont(ofSize: fontSize, weight: .medium)
        let advances = label.indices.map { index in
            let character = label[index]
            if character.isWhitespace { return fontSize * 16 / 44 }
            let width = (String(character) as NSString).size(withAttributes: [.font: font]).width
            return width + (character.isLetter ? fontSize / 11 : 0)
        }
        // Optical centering accounts for the side bearings of the weekday and day.
        span = advances.reduce(0, +)
        var cursor = 2 - span / 2
        glyphs = zip(label.indices, advances).compactMap { index, width in
            defer { cursor += width }
            guard !label[index].isWhitespace else { return nil }
            let angle = Angle.radians(Double.pi + Double((cursor + width / 2) / radius))
            return Glyph(id: index.utf16Offset(in: label), text: String(label[index]), angle: angle)
        }
    }

    var body: some View {
        ZStack {
            ForEach(glyphs) { glyph in
                Text(verbatim: glyph.text)
                    .font(.system(size: fontSize * scale, weight: .medium))
                    .fixedSize()
                    .offset(y: -radius * scale)
                    .rotationEffect(glyph.angle)
            }
        }
    }
}

struct ClockFace: View {
    let settings: ClockSettings
    let colors: DialColors
    let date: Date
    let zone: TimeZone
    let dateLabel: String
    var accented = false

    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        GeometryReader { geometry in
            let side = min(geometry.size.width, geometry.size.height)
            let scale = side / 494
            ZStack {
                dialBackground(scale: scale)
                    .frame(width: 369 * scale, height: 369 * scale)
                if settings.dial == .scallop {
                    scallopHands(side: side, scale: scale)
                } else {
                    classicHands(side: side, scale: scale)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: dateLabel))
    }

    @ViewBuilder
    private func dialBackground(scale: CGFloat) -> some View {
        switch settings.dial {
        case .scallop:
            if !settings.usesRimGaps {
                surface(ScallopShape(), scale: scale)
            }
        case .clover:
            surface(CloverShape(), scale: scale)
        case .numeral:
            surface(Circle(), scale: scale)
                .overlay {
                    if settings.outline {
                        HourNumerals()
                            .stroke(colors.ink.opacity(0.76), style: StrokeStyle(lineWidth: 4 * scale, lineJoin: .round))
                    } else {
                        HourNumerals().fill(colors.minute, style: FillStyle(eoFill: true))
                    }
                }
        case .day:
            surface(Circle(), scale: scale)
                .overlay {
                    // The localized day is the last component of the shared calendar label.
                    let day = dateLabel.split(separator: " ").last ?? ""
                    Text(verbatim: String(day))
                        .font(.system(size: 31 * scale))
                        .foregroundStyle(settings.outline ? colors.ink : colors.face)
                        .frame(width: 73 * scale, height: 49 * scale)
                        .background {
                            let window = RoundedRectangle(cornerRadius: 16 * scale, style: .circular)
                            if settings.outline {
                                window.strokeBorder(colors.ink, lineWidth: 4 * scale)
                            } else {
                                window.fill(scheme == .dark ? colors.minute : colors.hour)
                            }
                        }
                        .offset(x: 128 * scale)
                }
        }
    }

    private var outlineOpacity: Double {
        settings.finish == .solid || reduceTransparency ? 0.86 : 0.55
    }

    @ViewBuilder
    private func surface<S: Shape>(_ shape: S, scale: CGFloat) -> some View {
        let solid = settings.finish == .solid || reduceTransparency
        if settings.outline {
            shape.stroke(accented ? .white : colors.hour, lineWidth: 6 * scale)
                .opacity(outlineOpacity)
        } else {
            shape.fill(accented ? .white : colors.face)
                .opacity(accented ? (solid ? 0.31 : 0.15) : (solid ? 1 : 0.68))
        }
    }

    @ViewBuilder
    private func scallopHands(side: CGFloat, scale: CGFloat) -> some View {
        let inside = settings.position == .inner
        let diameter: CGFloat = inside ? 35 : 45
        let label = DialDate(label: dateLabel, scale: scale, radius: settings.position.layout.dateRadius,
                             fontSize: inside ? 35 : 44)
        let rim = settings.usesRimGaps ? ScallopRim(
            sectors: RimSectors(dateSpan: label.span, dotDiameter: diameter), scale: scale,
            color: accented ? .white : colors.hour, opacity: outlineOpacity
        ) : nil
        ZStack {
            Group {
                if settings.handStyle == .outline {
                    Circle().strokeBorder(colors.dot, lineWidth: 6 * scale)
                } else {
                    Circle().fill(colors.dot)
                }
            }
            .frame(width: diameter * scale, height: diameter * scale)
            .offset(y: -settings.reach(of: .second) * scale)
            .widgetAccentable()
            label.foregroundStyle(colors.ink)
        }
        .frame(width: side, height: side)
        .modifier(rotation(.second, rim: rim))

        pointer(.hour, width: 31, side: side, color: colors.hour, hollow: settings.outlinedHour)
            .modifier(rotation(.hour))
        pointer(.minute, width: 31, side: side, color: colors.minute, hollow: settings.outlinedMinute)
            .widgetAccentable()
            .modifier(rotation(.minute))
    }

    @ViewBuilder
    private func classicHands(side: CGFloat, scale: CGFloat) -> some View {
        let day = settings.dial == .day
        pointer(.hour, width: day ? 26 : 22, side: side, color: colors.hour, hollow: settings.outlinedHour)
            .modifier(rotation(.hour))
        pointer(.minute, width: settings.outlinedMinute ? 11 : 6, side: side,
                color: colors.ink, hollow: settings.outlinedMinute)
            .widgetAccentable()
            .modifier(rotation(.minute))
        ZStack {
            pointer(.second, width: 1.8, side: side, color: colors.dot, hollow: false)
            Circle().fill(colors.dot).frame(width: 10 * scale, height: 10 * scale)
        }
        .modifier(rotation(.second))
    }

    private func rotation(_ hand: Hand, rim: ScallopRim? = nil) -> HandRotation {
        HandRotation(hand: hand, date: date, zone: zone, motion: settings.motion, rim: rim)
    }

    private func pointer(_ hand: Hand, width: CGFloat, side: CGFloat, color: Color, hollow: Bool) -> some View {
        let scale = side / 494
        let reach = settings.reach(of: hand)
        return Group {
            if hollow {
                Capsule().strokeBorder(color, lineWidth: min(5, width / 4) * scale)
            } else {
                Capsule().fill(color)
            }
        }
        .frame(width: width * scale, height: (reach + width) * scale)
        .offset(y: -reach * scale / 2)
        .frame(width: side, height: side)
    }
}
