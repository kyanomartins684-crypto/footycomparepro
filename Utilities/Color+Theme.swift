//
//  Color+Theme.swift
//  FootyComparePro
//
//  Color helpers used by the AppTheme system. Works on macOS and iOS.
//

import SwiftUI

extension Color {

    /// Creates a color from a `#RRGGBB` hex string (e.g. `"#0E7AC4"`).
    /// Returns a neutral gray when the string cannot be parsed.
    init(hex: String) {
        var cleaned = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleaned.hasPrefix("#") {
            cleaned.removeFirst()
        }
        guard cleaned.count == 6,
              let value = UInt64(cleaned, radix: 16) else {
            self = Color.gray
            return
        }
        let red = Double((value >> 16) & 0xFF) / 255.0
        let green = Double((value >> 8) & 0xFF) / 255.0
        let blue = Double(value & 0xFF) / 255.0
        self = Color(red: red, green: green, blue: blue)
    }

    /// `#RRGGBB` representation of the color (best effort via sRGB).
    var hexString: String {
        #if canImport(AppKit)
        guard let components = NSColor(self).usingColorSpace(.sRGB) else {
            return "#000000"
        }
        let red = Int((components.redComponent * 255).rounded())
        let green = Int((components.greenComponent * 255).rounded())
        let blue = Int((components.blueComponent * 255).rounded())
        #else
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        guard UIColor(self).getRed(&r, green: &g, blue: &b, alpha: &a) else {
            return "#000000"
        }
        let red = Int((r * 255).rounded())
        let green = Int((g * 255).rounded())
        let blue = Int((b * 255).rounded())
        #endif
        return String(format: "#%02X%02X%02X", red, green, blue)
    }

    /// Creates a color that automatically adapts to the current system
    /// appearance, using `light` in Light Mode and `dark` in Dark Mode.
    static func theme(light: PlatformColor, dark: PlatformColor) -> Color {
        #if canImport(AppKit)
        Color(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            return isDark ? dark : light
        })
        #else
        Color(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark ? dark : light
        })
        #endif
    }
}
