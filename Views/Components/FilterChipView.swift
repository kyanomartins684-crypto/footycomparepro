//
//  FilterChipView.swift
//  FootyComparePro
//

import SwiftUI

/// Small selectable chip used for filter options.
struct FilterChipView: View {

    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.callout.weight(.medium))
                .lineLimit(1)
                .fixedSize(horizontal: true, vertical: false)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(
                    Capsule()
                        .fill(isSelected ? AppTheme.accentBlue.opacity(0.22) : AppTheme.cardBackground)
                )
                .overlay(
                    Capsule()
                        .strokeBorder(isSelected ? AppTheme.accentBlue : AppTheme.separatorColor,
                                      lineWidth: isSelected ? 1.5 : 1)
                )
                .foregroundStyle(isSelected ? AppTheme.accentBlue : AppTheme.primaryText)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    HStack {
        FilterChipView(title: "GK", isSelected: true) {}
        FilterChipView(title: "ST", isSelected: false) {}
    }
    .padding(40)
}