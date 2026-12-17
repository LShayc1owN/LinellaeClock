import SwiftUI

/// The two visible sectors between the seconds dot at twelve and the date at six.
/// Angles use the same reference units and advances as the orbiting artwork.
struct RimSectors: Shape {
    let dateSpan: CGFloat
    let dotDiameter: CGFloat
    var inset: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        let layout = DialPosition.middle.layout
        let clearance = 11 + inset
        let dot = (dotDiameter / 2 + clearance) / layout.dotRadius
        let date = min(.pi / 2, (dateSpan / 2 + clearance) / layout.dateRadius)
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        var path = Path()
        func sector(from start: CGFloat, to end: CGFloat) {
            path.move(to: center)
            path.addArc(center: center, radius: radius,
                        startAngle: .radians(start - .pi / 2),
                        endAngle: .radians(end - .pi / 2), clockwise: false)
            path.closeSubpath()
        }
        sector(from: dot, to: .pi - date)
        sector(from: .pi + date, to: 2 * .pi - dot)
        return path
    }
}

/// Cut the centerline before stroking so the ends stay round on peaks and valleys.
struct OpenScallop: Shape {
    let sectors: RimSectors
    var degrees: Double

    var animatableData: Double {
        get { degrees }
        set { degrees = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let rotate = CGAffineTransform(translationX: rect.midX, y: rect.midY)
            .rotated(by: degrees * .pi / 180)
            .translatedBy(x: -rect.midX, y: -rect.midY)
        let visible = sectors.path(in: rect).applying(rotate)
        let margin = min(rect.width, rect.height) * (494 - 369) / (2 * 494)
        let rim = ScallopShape().path(in: rect.insetBy(dx: margin, dy: margin))
        return rim.lineIntersection(visible)
    }
}

struct ScallopRim {
    let sectors: RimSectors
    let scale: CGFloat
    let color: Color
    let opacity: Double

    func at(_ degrees: Double) -> some View {
        OpenScallop(sectors: sectors, degrees: degrees)
            .stroke(color, style: StrokeStyle(lineWidth: 6 * scale, lineCap: .round, lineJoin: .round))
            .opacity(opacity)
    }
}
