import Foundation
import PaletteColor

/// An opaque, portable sRGB color. The photo never needs to leave the app.
struct MonetSeed: Equatable, Sendable {
    static let standard = MonetSeed(rgb: 0x8064C6)
    let rgb: UInt32

    init(rgb: UInt32) {
        self.rgb = rgb & 0xFFFFFF
    }

    init?(hex: String) {
        var digits = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if digits.first == "#" { digits.removeFirst() }
        guard digits.utf8.count == 6, digits.allSatisfy(\.isHexDigit),
              let rgb = UInt32(digits, radix: 16) else { return nil }
        self.init(rgb: rgb)
    }

    var hex: String { String(format: "%06X", rgb) }

    func colors(dark: Bool) -> DialColors {
        let seed = HCT(rgb: rgb)
        // Keep neutral seeds neutral. Limit chroma on the large surfaces and
        // reserve the strongest accent for the longer hand.
        let chroma = min(seed.chroma, 64)
        func tone(_ lightTone: Double, _ darkTone: Double, strength: Double) -> Int {
            Int(HCT(hue: seed.hue, chroma: chroma * strength,
                    tone: dark ? darkTone : lightTone).color.rgb)
        }
        return DialColors(tone(91, 24, strength: 0.45),
                          tone(35, 91, strength: 0.85),
                          tone(59, 71, strength: 1),
                          tone(25, 82, strength: 0.65),
                          tone(21, 94, strength: 0.5))
    }
}
