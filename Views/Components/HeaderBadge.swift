//
//  HeaderBadge.swift
//  FootyComparePro
//

import SwiftUI

/// Small icon + label badge used in header bars.
struct HeaderBadge: View {

    let symbol: String
    let text: String

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: symbol)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(AppTheme.accentBlue)
                .accessibilityHidden(true)
            Text(text)
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppTheme.secondaryText)
                .lineLimit(1)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(
            Capsule().fill(AppTheme.cardBackground)
        )
        .overlay(
            Capsule().strokeBorder(AppTheme.separatorColor.opacity(0.6), lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
    }
}
