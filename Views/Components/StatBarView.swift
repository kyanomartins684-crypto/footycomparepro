//
//  StatBarView.swift
//  FootyComparePro
//

import SwiftUI

/// Horizontal progress bar for a single attribute value.
struct StatBarView: View {

    let value: Int
    var maxValue: Int = 99
    var color: Color = AppTheme.accentBlue

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(AppTheme.separatorColor.opacity(0.5))
                Capsule()
                    .fill(color)
                    .frame(width: max(4, geometry.size.width * CGFloat(value) / CGFloat(maxValue)))
            }
        }
        .frame(height: 6)
        .accessibilityHidden(true)
    }
}

#Preview {
    VStack(spacing: 12) {
        StatBarView(value: 94, color: AppTheme.accentGreen)
        StatBarView(value: 62, color: AppTheme.accentOrange)
        StatBarView(value: 81, color: AppTheme.accentBlue)
    }
    .padding(40)
    .frame(width: 300)
}