//
//  AppTheme.swift
//  FootyComparePro
//
//  Central color system. Every color adapts to Light and Dark appearance.
//  The Dark palette follows a Football Manager style: deep navy surfaces,
//  dark panels, bright green highlights and clear stat tiles.
//

import SwiftUI

/// Central color system. Every color adapts to Light and Dark appearance.
enum AppTheme {

    // MARK: - Surfaces

    static let appBackground = Color.adaptive(
        light: (0.945, 0.955, 0.970),
        dark: (0.045, 0.065, 0.105)
    )
    static let sidebarBackground = Color.adaptive(
        light: (0.915, 0.928, 0.950),
        dark: (0.060, 0.085, 0.135)
    )
    static let cardBackground = Color.adaptive(
        light: (0.985, 0.990, 1.000),
        dark: (0.085, 0.115, 0.175)
    )
    static let elevatedCardBackground = Color.adaptive(
        light: (1.000, 1.000, 1.000),
        dark: (0.120, 0.155, 0.225)
    )
    /// Header strip inside a panel (FM style section bar).
    static let panelHeaderBackground = Color.adaptive(
        light: (0.935, 0.945, 0.965),
        dark: (0.115, 0.150, 0.220)
    )
    /// Background of a small stat tile.
    static let statTileBackground = Color.adaptive(
        light: (0.955, 0.965, 0.985),
        dark: (0.100, 0.135, 0.205)
    )

    // MARK: - Text

    static let primaryText = Color.adaptive(
        light: (0.10, 0.12, 0.16),
        dark: (0.94, 0.95, 0.97)
    )
    static let secondaryText = Color.adaptive(
        light: (0.42, 0.45, 0.50),
        dark: (0.60, 0.65, 0.72)
    )

    // MARK: - Accents

    static let accentBlue = Color.adaptive(
        light: (0.05, 0.42, 0.95),
        dark: (0.28, 0.60, 1.00)
    )
    static let accentGreen = Color.adaptive(
        light: (0.05, 0.58, 0.35),
        dark: (0.25, 0.80, 0.55)
    )
    static let accentGold = Color.adaptive(
        light: (0.78, 0.58, 0.10),
        dark: (0.96, 0.78, 0.30)
    )
    static let accentOrange = Color.adaptive(
        light: (0.85, 0.46, 0.12),
        dark: (0.98, 0.62, 0.30)
    )
    static let accentRed = Color.adaptive(
        light: (0.80, 0.20, 0.22),
        dark: (0.95, 0.35, 0.38)
    )
    /// Bright FM style highlight green.
    static let fmGreen = Color.adaptive(
        light: (0.03, 0.62, 0.38),
        dark: (0.18, 0.90, 0.55)
    )
    /// Pitch green used on formation graphics.
    static let pitchGreen = Color.adaptive(
        light: (0.10, 0.48, 0.26),
        dark: (0.08, 0.36, 0.22)
    )

    // MARK: - Rating colors

    static let ratingElite = accentGold
    static let ratingGood = accentGreen
    static let ratingAverage = accentBlue
    static let ratingLow = accentOrange

    // MARK: - Result colors

    static let winGreen = accentGreen
    static let drawGray = secondaryText
    static let lossRed = accentRed

    // MARK: - Separators and charts

    static let separatorColor = Color.adaptive(
        light: (0.80, 0.80, 0.80),
        dark: (0.26, 0.32, 0.42)
    )
    static let cardBorderColor = Color.adaptive(
        light: (0.82, 0.84, 0.88),
        dark: (0.20, 0.27, 0.38)
    )
    static let chartGridColor = Color.adaptive(
        light: (0.78, 0.78, 0.78),
        dark: (0.34, 0.40, 0.50)
    )

    // MARK: - Rating → color mapping

    static func color(for rating: Int) -> Color {
        switch RatingCategory.category(for: rating) {
        case .elite: ratingElite
        case .excellent: ratingGood
        case .strong: ratingAverage
        case .developing: ratingAverage
        case .limited: ratingLow
        }
    }

    static func color(for category: RatingCategory) -> Color {
        switch category {
        case .elite: ratingElite
        case .excellent: ratingGood
        case .strong: ratingAverage
        case .developing: ratingAverage
        case .limited: ratingLow
        }
    }

    static func attributeColor(_ value: Int) -> Color {
        color(for: value)
    }

    // MARK: - Accent color picker

    static func accentColor(named name: String) -> Color {
        switch name {
        case "green": .green
        case "gold": .yellow
        case "purple": .purple
        case "orange": .orange
        case "red": .red
        default: accentBlue
        }
    }
}
