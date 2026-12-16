import SwiftUI

extension Color {
    init(rgb: Int) {
        self.init(.sRGB, red: Double(rgb >> 16 & 255) / 255,
                  green: Double(rgb >> 8 & 255) / 255,
                  blue: Double(rgb & 255) / 255)
    }
}

struct DialColors {
    let face: Color
    let hour: Color
    let minute: Color
    let dot: Color
    let ink: Color

    init(_ face: Int, _ hour: Int, _ minute: Int, _ dot: Int, _ ink: Int) {
        self.face = Color(rgb: face)
        self.hour = Color(rgb: hour)
        self.minute = Color(rgb: minute)
        self.dot = Color(rgb: dot)
        self.ink = Color(rgb: ink)
    }
}

extension ClockSettings {
    func colors(dark: Bool) -> DialColors {
        switch (palette, dark) {
        case (.monet, _): seed.colors(dark: dark)
        case (.peach, false): .init(0xFFDAD1, 0xA04132, 0xEA7460, 0x58352F, 0x552B23)
        case (.lavender, false): .init(0xE9DDFF, 0x5E4093, 0xAA84E5, 0x3E305D, 0x3D2A59)
        case (.mint, false): .init(0xC1F1DA, 0x13604C, 0x48B990, 0x133F39, 0x133F39)
        case (.haze, false): .init(0xD1E6FF, 0x305D8F, 0x70A9EA, 0x1E3D62, 0x1A385A)
        case (.butter, false): .init(0xFFEDB1, 0x87541C, 0xE99E35, 0x583A1B, 0x512F12)
        case (.peach, true): .init(0x542F2C, 0xFFDBD2, 0xFA8F7D, 0xFFC499, 0xFFE4DF)
        case (.lavender, true): .init(0x413259, 0xEEDFFF, 0xBDA1FF, 0xF9C4DF, 0xF4E7FF)
        case (.mint, true): .init(0x1F473B, 0xC0F5DD, 0x60D3AC, 0xE2EDAC, 0xD8FFEB)
        case (.haze, true): .init(0x263E5E, 0xD7EBFF, 0x84B8F9, 0xC4D6FF, 0xE3F0FF)
        case (.butter, true): .init(0x513D1D, 0xFFEFB3, 0xFFB855, 0xFFD2A7, 0xFFF1D3)
        }
    }
}
