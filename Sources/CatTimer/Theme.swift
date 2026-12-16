import SwiftUI

enum Theme: String, CaseIterable {
    case linear, cream, nord, rosePine

    var name: String {
        switch self {
        case .linear: return "Linear"
        case .cream: return "Cream"
        case .nord: return "Nord"
        case .rosePine: return "Rosé Pine"
        }
    }

    var palette: Palette {
        switch self {
        case .linear:
            return Palette(background: 0x18191C, surface: 0x26272B, border: 0x3B3C41,
                           text: 0xF4F4F5, secondary: 0xADAFB7, accent: 0xB1AEFF,
                           button: 0x635ACB, buttonText: 0xFFFFFF)
        case .cream:
            return Palette(background: 0xFFF8E9, surface: 0xF2EAD9, border: 0xD7CDB7,
                           text: 0x141610, secondary: 0x605F50, accent: 0x116444,
                           button: 0x186949, buttonText: 0xFFFCF2)
        case .nord:
            return Palette(background: 0x2E3440, surface: 0x3B4252, border: 0x525D70,
                           text: 0xECEFF4, secondary: 0xC2CDDE, accent: 0x94D9E7,
                           button: 0x88C0D0, buttonText: 0x202B38)
        case .rosePine:
            return Palette(background: 0x191724, surface: 0x2B283D, border: 0x47405E,
                           text: 0xE0DEF4, secondary: 0xB6ADCA, accent: 0xF6C177,
                           button: 0xEBBCBA, buttonText: 0x241E31)
        }
    }
}

struct Palette {
    let background, surface, border: Color
    let text, secondary, accent: Color
    let button, buttonText: Color

    var selected: Color { accent.opacity(0.13) }

    fileprivate init(background: Int, surface: Int, border: Int, text: Int, secondary: Int,
                     accent: Int, button: Int, buttonText: Int) {
        self.background = Color(rgb: background)
        self.surface = Color(rgb: surface)
        self.border = Color(rgb: border)
        self.text = Color(rgb: text)
        self.secondary = Color(rgb: secondary)
        self.accent = Color(rgb: accent)
        self.button = Color(rgb: button)
        self.buttonText = Color(rgb: buttonText)
    }
}

private extension Color {
    init(rgb: Int) {
        self.init(.sRGB, red: Double(rgb >> 16) / 255,
                  green: Double((rgb >> 8) & 255) / 255, blue: Double(rgb & 255) / 255)
    }
}
