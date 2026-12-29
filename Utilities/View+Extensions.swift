//
//  View+Extensions.swift
//  FootyComparePro
//

import SwiftUI

extension View {

    /// Standard card surface: rounded rectangle with a subtle border and no
    /// shadow. Shadows are expensive on scrollable desktop surfaces, so this
    /// keeps the app buttery at 60 fps.
    func cardSurface(cornerRadius: CGFloat = 16) -> some View {
        modifier(CardSurfaceModifier(cornerRadius: cornerRadius))
    }

    /// Elevated card surface used for featured and prominent content.
    /// Still cheap: a slightly stronger border rather than a shadow.
    func elevatedCardSurface(cornerRadius: CGFloat = 18) -> some View {
        modifier(CardSurfaceModifier(cornerRadius: cornerRadius))
    }

    /// Large section heading style used across the app.
    func sectionTitleStyle() -> some View {
        font(.title3.weight(.semibold))
            .foregroundStyle(AppTheme.primaryText)
    }

    /// Muted secondary label style.
    func secondaryLabelStyle() -> some View {
        font(.callout)
            .foregroundStyle(AppTheme.secondaryText)
    }
}

/// Backing modifier for `cardSurface` and `elevatedCardSurface`.
private struct CardSurfaceModifier: ViewModifier {
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(AppTheme.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(AppTheme.separatorColor, lineWidth: 1)
            )
    }
}