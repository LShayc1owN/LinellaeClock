import SwiftUI

struct CloverShape: Shape {
    func path(in rect: CGRect) -> Path {
        // Rotate a single lobe around the dial. Neighbouring lobes meet with
        // horizontal or vertical tangents at each shallow indentation.
        let scale = min(rect.width, rect.height) / 371
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.midY - 164 * scale))
        for quarter in 0..<4 {
            let transform = CGAffineTransform(translationX: rect.midX, y: rect.midY)
                .rotated(by: CGFloat(quarter) * .pi / 2)
                .scaledBy(x: scale, y: scale)
            func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
                CGPoint(x: x, y: y).applying(transform)
            }
            path.addCurve(to: point(89, -185.5), control1: point(39, -164), control2: point(49, -185.5))
            path.addCurve(to: point(185.5, -89), control1: point(142.3, -185.5), control2: point(185.5, -142.3))
            path.addCurve(to: point(164, 0), control1: point(185.5, -49), control2: point(164, -39))
        }
        path.closeSubpath()
        return path
    }
}

/// Fixed outlines keep the wide counters, flat terminals and spacing of the
/// four hour markers independent of the system font and text size.
struct HourNumerals: Shape {
    func path(in rect: CGRect) -> Path {
        let scale = min(rect.width, rect.height) / 371
        let transform = CGAffineTransform(translationX: rect.midX, y: rect.midY)
            .scaledBy(x: scale, y: scale)
            .translatedBy(x: -185.5, y: -185.5)
        return Self.markers.applying(transform)
    }

    private static let markers: Path = {
        var path = Path()
        // 12
        path.move(to: CGPoint(x: 112, y: 54))
        path.addLine(to: CGPoint(x: 150, y: 33))
        path.addLine(to: CGPoint(x: 171, y: 33))
        path.addLine(to: CGPoint(x: 171, y: 142))
        path.addLine(to: CGPoint(x: 138, y: 142))
        path.addLine(to: CGPoint(x: 138, y: 65))
        path.addLine(to: CGPoint(x: 120, y: 75))
        path.closeSubpath()
        path.move(to: CGPoint(x: 178, y: 60))
        path.addCurve(to: CGPoint(x: 219, y: 31), control1: CGPoint(x: 183, y: 42), control2: CGPoint(x: 198, y: 31))
        path.addCurve(to: CGPoint(x: 255, y: 62), control1: CGPoint(x: 241, y: 31), control2: CGPoint(x: 255, y: 42))
        path.addCurve(to: CGPoint(x: 235, y: 98), control1: CGPoint(x: 255, y: 76), control2: CGPoint(x: 248, y: 86))
        path.addLine(to: CGPoint(x: 217, y: 115))
        path.addLine(to: CGPoint(x: 258, y: 115))
        path.addLine(to: CGPoint(x: 258, y: 142))
        path.addLine(to: CGPoint(x: 179, y: 142))
        path.addLine(to: CGPoint(x: 179, y: 116))
        path.addLine(to: CGPoint(x: 216, y: 80))
        path.addCurve(to: CGPoint(x: 214, y: 60), control1: CGPoint(x: 227, y: 69), control2: CGPoint(x: 223, y: 60))
        path.addQuadCurve(to: CGPoint(x: 204, y: 70), control: CGPoint(x: 207, y: 60))
        path.closeSubpath()

        // 3
        path.move(to: CGPoint(x: 268, y: 158))
        path.addCurve(to: CGPoint(x: 342, y: 164), control1: CGPoint(x: 280, y: 126), control2: CGPoint(x: 342, y: 128))
        path.addQuadCurve(to: CGPoint(x: 328, y: 187), control: CGPoint(x: 342, y: 180))
        path.addQuadCurve(to: CGPoint(x: 347, y: 214), control: CGPoint(x: 347, y: 193))
        path.addCurve(to: CGPoint(x: 265, y: 223), control1: CGPoint(x: 347, y: 256), control2: CGPoint(x: 279, y: 264))
        path.addLine(to: CGPoint(x: 290, y: 211))
        path.addCurve(to: CGPoint(x: 313, y: 211), control1: CGPoint(x: 296, y: 226), control2: CGPoint(x: 313, y: 223))
        path.addQuadCurve(to: CGPoint(x: 302, y: 200), control: CGPoint(x: 313, y: 200))
        path.addLine(to: CGPoint(x: 292, y: 200))
        path.addLine(to: CGPoint(x: 292, y: 181))
        path.addLine(to: CGPoint(x: 302, y: 181))
        path.addCurve(to: CGPoint(x: 292, y: 171), control1: CGPoint(x: 322, y: 181), control2: CGPoint(x: 307, y: 150))
        path.closeSubpath()

        // 9 and its inverted counterpart, 6. Use even-odd fill for the holes.
        var nine = Path()
        nine.move(to: CGPoint(x: 50, y: 211))
        nine.addCurve(to: CGPoint(x: 24, y: 174), control1: CGPoint(x: 34, y: 207), control2: CGPoint(x: 24, y: 192))
        nine.addCurve(to: CGPoint(x: 105, y: 175), control1: CGPoint(x: 24, y: 123), control2: CGPoint(x: 105, y: 122))
        nine.addCurve(to: CGPoint(x: 91, y: 207), control1: CGPoint(x: 105, y: 187), control2: CGPoint(x: 100, y: 196))
        nine.addLine(to: CGPoint(x: 58, y: 250))
        nine.addLine(to: CGPoint(x: 35, y: 233))
        nine.closeSubpath()
        nine.addEllipse(in: CGRect(x: 53, y: 162, width: 22, height: 23))
        path.addPath(nine)
        path.addPath(nine, transform: CGAffineTransform(a: -1, b: 0, c: 0, d: -1, tx: 250.5, ty: 488))
        return path
    }()
}
