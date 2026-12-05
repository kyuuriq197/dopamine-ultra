import SwiftUI
import UIKit

struct DopamineTheme: Identifiable, Equatable {
    let key: String
    let name: String
    let imageName: String
    let actionMenuHex: String
    let windowHex: String
    let titleShadow: Bool

    var id: String { key }

    static let all: [DopamineTheme] = [
        DopamineTheme(key: "default", name: "Dopamine", imageName: "Background_Green",
                      actionMenuHex: "723F3F3F", windowHex: "994C4C4C", titleShadow: false),
        DopamineTheme(key: "ellekit", name: "ElleKit", imageName: "Background_ElleKit",
                      actionMenuHex: "3F610C71", windowHex: "6009040A", titleShadow: true),
        DopamineTheme(key: "blue", name: "Deep Blue Sky", imageName: "Background_Blue",
                      actionMenuHex: "3F0C2571", windowHex: "6004050A", titleShadow: false),
        DopamineTheme(key: "red", name: "Blood Sky", imageName: "Background_Red",
                      actionMenuHex: "5F560808", windowHex: "600A0404", titleShadow: false),
        DopamineTheme(key: "purple", name: "Desert Dusk", imageName: "Background_Purple",
                      actionMenuHex: "4F150C71", windowHex: "6008040A", titleShadow: false)
    ]

    static var fallback: DopamineTheme { all[0] }

    static func theme(for key: String) -> DopamineTheme {
        all.first(where: { $0.key == key }) ?? fallback
    }
}

extension Color {
    /// Supports RRGGBB and AARRGGBB (the format used by Dopamine's Themes.plist).
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)

        let hasAlpha = cleaned.count == 8
        let alpha = hasAlpha ? Double((value & 0xFF00_0000) >> 24) / 255.0 : 1.0
        let red = Double((value & 0x00FF_0000) >> 16) / 255.0
        let green = Double((value & 0x0000_FF00) >> 8) / 255.0
        let blue = Double(value & 0x0000_00FF) / 255.0

        self.init(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
    }
}

struct DopaminePalette {
    let isLight: Bool
    let primary: Color
    let secondary: Color
    let tertiary: Color
    let card: Color
    let panel: Color
    let separator: Color
    let field: Color
    let accent: Color
    let danger: Color
    let warning: Color
    let success: Color
    let scrim: Color
    let backgroundWash: Color
    let shadeTop: Color
    let shadeBottom: Color

    static func make(theme: DopamineTheme, scheme: ColorScheme) -> DopaminePalette {
        if scheme == .light {
            return DopaminePalette(
                isLight: true,
                primary: Color(hex: "151A19"),
                secondary: Color(hex: "151A19").opacity(0.62),
                tertiary: Color(hex: "151A19").opacity(0.40),
                card: Color.white.opacity(0.58),
                panel: Color.white.opacity(0.94),
                separator: Color.black.opacity(0.10),
                field: Color.black.opacity(0.06),
                accent: Color(hex: "168A4D"),
                danger: Color(hex: "C93636"),
                warning: Color(hex: "A86400"),
                success: Color(hex: "168A4D"),
                scrim: Color.black.opacity(0.28),
                backgroundWash: Color.white.opacity(0.50),
                shadeTop: Color.white.opacity(0.18),
                shadeBottom: Color.white.opacity(0.52)
            )
        } else {
            return DopaminePalette(
                isLight: false,
                primary: .white,
                secondary: Color.white.opacity(0.62),
                tertiary: Color.white.opacity(0.40),
                card: Color(hex: theme.actionMenuHex),
                panel: Color(hex: theme.windowHex),
                separator: Color.white.opacity(0.16),
                field: Color.white.opacity(0.10),
                accent: Color(hex: "3DDC84"),
                danger: Color(hex: "FF6B6B"),
                warning: Color(hex: "FFB340"),
                success: Color(hex: "3DDC84"),
                scrim: Color.black.opacity(0.48),
                backgroundWash: Color.black.opacity(0.08),
                shadeTop: Color.black.opacity(0.16),
                shadeBottom: Color.black.opacity(0.30)
            )
        }
    }
}

private struct DopaminePaletteKey: EnvironmentKey {
    static let defaultValue = DopaminePalette.make(theme: .fallback, scheme: .dark)
}

extension EnvironmentValues {
    var dopaminePalette: DopaminePalette {
        get { self[DopaminePaletteKey.self] }
        set { self[DopaminePaletteKey.self] = newValue }
    }
}

enum Haptics {
    static func light() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func medium() {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    static func warning() {
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }

    static func error() {
        UINotificationFeedbackGenerator().notificationOccurred(.error)
    }
}
