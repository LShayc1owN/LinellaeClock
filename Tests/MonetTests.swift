import SwiftUI
import Testing
@testable import LinellaeClock

struct MonetTests {
    @Test func hexColors() {
        #expect(MonetSeed(hex: "  #00aBcD\n")?.hex == "00ABCD")
        #expect(MonetSeed(hex: "000000")?.rgb == 0)
        #expect(MonetSeed(hex: "ffffff")?.rgb == 0xFFFFFF)
        for invalid in ["", "#FFF", "+FFFFF", "GGGGGG", "FF00FF00", "##00FF00"] {
            #expect(MonetSeed(hex: invalid) == nil)
        }
    }

    @Test(arguments: [0x000000, 0xFFFFFF, 0x808080, 0x0000FF, 0xFF0000, 0x00FF00, 0xFFEE11] as [UInt32])
    func tonesPreserveLegibility(rgb: UInt32) {
        func luminance(_ color: Color) -> Float {
            let value = color.resolve(in: EnvironmentValues())
            return 0.2126 * value.linearRed + 0.7152 * value.linearGreen + 0.0722 * value.linearBlue
        }
        for dark in [false, true] {
            let colors = ClockSettings(palette: .monet, seed: MonetSeed(rgb: rgb)).colors(dark: dark)
            let face = luminance(colors.face)
            let ink = luminance(colors.ink)
            #expect((max(face, ink) + 0.05) / (min(face, ink) + 0.05) >= 4.5)
            #expect((luminance(colors.hour) > luminance(colors.minute)) == dark)
            #expect((luminance(colors.minute) > face) == dark)
        }
    }

    @Test @MainActor func photoExtraction() async throws {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 180, height: 160))
        let data = renderer.pngData { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 50, y: 50, width: 80, height: 60))
        }
        let seed = try await PhotoSeed.extract(from: data)
        #expect(seed.rgb == 0xFF0000)
        let transparent = renderer.pngData { _ in }
        for invalid in [transparent, Data([1, 2, 3])] {
            await #expect(throws: PhotoSeed.Error.unreadable) {
                try await PhotoSeed.extract(from: invalid)
            }
        }
    }
}
