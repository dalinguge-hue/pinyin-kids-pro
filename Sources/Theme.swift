import SwiftUI
import UIKit

// MARK: - 颜色

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: alpha
        )
    }
}

enum Theme {
    static let bgTop = Color(hex: 0xFFF9F1)
    static let bgBottom = Color(hex: 0xFFEAD6)
    static let ink = Color(hex: 0x2F2A26)
    static let inkSoft = Color(hex: 0x7B7066)
    static let inkFaint = Color(hex: 0xA79C92)
    static let primary = Color(hex: 0xFF7A3D)
    static let primaryDeep = Color(hex: 0xE4571E)
    static let accent = Color(hex: 0xFFB23F)
    static let success = Color(hex: 0x1F9D63)
    static let successSoft = Color(hex: 0xE6F8EE)
    static let danger = Color(hex: 0xD94A4A)
    static let dangerSoft = Color(hex: 0xFDECEC)
    static let star = Color(hex: 0xFFAE1F)
    static let starOff = Color(hex: 0xE8DFD4)
    static let divider = Color(hex: 0xF1E7DB)
    static let shadow = Color(hex: 0x7A5A3A).opacity(0.13)
    static let cream = Color(hex: 0xFFF4E6)
    static let card = Color.white
}

// MARK: - 字体

extension Font {
    static func rounded(_ size: CGFloat, _ weight: Font.Weight = .semibold) -> Font {
        Font.system(size: size, weight: weight, design: .rounded)
    }
}

// MARK: - 关卡配色

struct LevelPalette {
    let start: Color
    let end: Color
    let soft: Color
    let deep: Color
    let shadow: Color

    static func named(_ name: String) -> LevelPalette {
        switch name {
        case "sunrise":
            return LevelPalette(start: Color(hex: 0xFFC15A), end: Color(hex: 0xFF8A3D),
                                soft: Color(hex: 0xFFF1E2), deep: Color(hex: 0xD25B14),
                                shadow: Color(hex: 0xFF8A3D).opacity(0.30))
        case "amber":
            return LevelPalette(start: Color(hex: 0xFFD36B), end: Color(hex: 0xF4A020),
                                soft: Color(hex: 0xFFF6DE), deep: Color(hex: 0xB06C00),
                                shadow: Color(hex: 0xF4A020).opacity(0.28))
        case "coral":
            return LevelPalette(start: Color(hex: 0xFF9A8B), end: Color(hex: 0xFF5E62),
                                soft: Color(hex: 0xFFECEA), deep: Color(hex: 0xC93F44),
                                shadow: Color(hex: 0xFF5E62).opacity(0.28))
        case "mint":
            return LevelPalette(start: Color(hex: 0x6EDCA8), end: Color(hex: 0x22A566),
                                soft: Color(hex: 0xE6F8EE), deep: Color(hex: 0x167A4A),
                                shadow: Color(hex: 0x22A566).opacity(0.28))
        case "ocean":
            return LevelPalette(start: Color(hex: 0x5BC0EB), end: Color(hex: 0x2E86DE),
                                soft: Color(hex: 0xE8F3FC), deep: Color(hex: 0x1C64B0),
                                shadow: Color(hex: 0x2E86DE).opacity(0.28))
        case "berry":
            return LevelPalette(start: Color(hex: 0xFF9BCB), end: Color(hex: 0xE84393),
                                soft: Color(hex: 0xFFEBF4), deep: Color(hex: 0xB42A6C),
                                shadow: Color(hex: 0xE84393).opacity(0.28))
        case "grape":
            return LevelPalette(start: Color(hex: 0xA79BFF), end: Color(hex: 0x6C5CE7),
                                soft: Color(hex: 0xEFEDFF), deep: Color(hex: 0x4C3DC4),
                                shadow: Color(hex: 0x6C5CE7).opacity(0.28))
        case "sky":
            return LevelPalette(start: Color(hex: 0x6FD8E8), end: Color(hex: 0x2AA7C4),
                                soft: Color(hex: 0xE6F8FB), deep: Color(hex: 0x1A7B91),
                                shadow: Color(hex: 0x2AA7C4).opacity(0.28))
        case "gold":
            return LevelPalette(start: Color(hex: 0xFFD36B), end: Color(hex: 0xF2A516),
                                soft: Color(hex: 0xFFF5DB), deep: Color(hex: 0xAD7400),
                                shadow: Color(hex: 0xF2A516).opacity(0.28))
        case "ember":
            return LevelPalette(start: Color(hex: 0xFF9F6B), end: Color(hex: 0xE8572A),
                                soft: Color(hex: 0xFFEEE4), deep: Color(hex: 0xB23F18),
                                shadow: Color(hex: 0xE8572A).opacity(0.28))
        default:
            return LevelPalette(start: Color(hex: 0xFFC15A), end: Color(hex: 0xFF8A3D),
                                soft: Color(hex: 0xFFF1E2), deep: Color(hex: 0xD25B14),
                                shadow: Color(hex: 0xFF8A3D).opacity(0.30))
        }
    }
}

// MARK: - 触感反馈

enum Haptics {
    static func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .light) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.prepare()
        generator.impactOccurred()
    }

    static func notify(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(type)
    }
}
