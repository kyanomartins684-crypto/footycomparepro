//
//  HonestNoteView.swift
//  FootyComparePro
//

import SwiftUI

/// Small note that tells the user plainly when data is missing or simulated.
struct HonestNoteView: View {

    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "info.circle")
                .foregroundStyle(AppTheme.secondaryText)
                .accessibilityHidden(true)
            Text(text)
                .font(.caption)
                .foregroundStyle(AppTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(AppTheme.cardBackground)
        )
        .accessibilityElement(children: .combine)
    }
}
