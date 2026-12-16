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
    let label: String
    let scale: CGFloat
    private let radius: CGFloat = 181
    private let fontSize: CGFloat = 44

    private struct Glyph: Identifiable {
        let id: String.Index
        let text: String
        let angle: Angle
    }

    // Measure at the reference size so the arc stays identical at every widget size.
    private var glyphs: [Glyph] {
        let font = UIFont.systemFont(ofSize: fontSize, weight: .medium)
        let advances = label.indices.map { index in
            let character = label[index]
            if character.isWhitespace { return CGFloat(16) }
            let width = (String(character) as NSString).size(withAttributes: [.font: font]).width
            return width + (character.isLetter ? 4 : 0)
        }
        // Optical centering accounts for the side bearings of the weekday and day.
        var cursor = 2 - advances.reduce(0, +) / 2
        return zip(label.indices, advances).compactMap { index, width in
            defer { cursor += width }
            guard !label[index].isWhitespace else { return nil }
            let angle = Angle.radians(Double.pi + Double((cursor + width / 2) / radius))
            return Glyph(id: index, text: String(label[index]), angle: angle)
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
    let date: Date
    let zone: TimeZone
    let dateLabel: String
    var accented = false

    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    var body: some View {
        GeometryReader { geometry in
            // All dimensions share the same 494-unit square, including the outer orbit.
            let side = min(geometry.size.width, geometry.size.height)
            let scale = side / 494
            let colors = settings.palette.colors(dark: scheme == .dark)
            let solid = settings.finish == .solid || reduceTransparency
            ZStack {
                ScallopShape()
                    .fill(accented ? Color.white : colors.face)
                    .frame(width: 369 * scale, height: 369 * scale)
                    .opacity(accented ? (solid ? 0.31 : 0.15) : (solid ? 1 : 0.68))

                ZStack {
                    Circle()
                        .fill(colors.dot)
                        .frame(width: 45 * scale, height: 45 * scale)
                        .offset(y: -190 * scale)
                        .widgetAccentable()
                    DialDate(label: dateLabel, scale: scale)
                        .foregroundStyle(colors.ink)
                }
                .frame(width: side, height: side)
                .modifier(HandRotation(hand: .second, date: date, zone: zone))

                pointer(reach: 76.5, side: side, color: colors.hour)
                    .modifier(HandRotation(hand: .hour, date: date, zone: zone))

                pointer(reach: 112, side: side, color: colors.minute)
                    .widgetAccentable()
                    .modifier(HandRotation(hand: .minute, date: date, zone: zone))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: dateLabel))
    }

    // Both rounded ends meet at the same pivot.
    private func pointer(reach: CGFloat, side: CGFloat, color: Color) -> some View {
        let scale = side / 494
        return Capsule()
            .fill(color)
            .frame(width: 31 * scale, height: (reach + 31) * scale)
            .offset(y: -reach * scale / 2)
            .frame(width: side, height: side)
    }
}
