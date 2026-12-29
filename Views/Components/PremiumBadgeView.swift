//
//  PremiumBadgeView.swift
//  FootyComparePro
//

import SwiftUI

/// Small gold "PRO" badge shown to subscribed users.
struct PremiumBadgeView: View {

    var compact: Bool = false

    var body: some View {
        Label {
            Text("PRO")
                .font(compact ? .caption2.weight(.heavy) : .caption.weight(.heavy))
        } icon: {
            Image(systemName: "crown.fill")
                .font(.caption)
        }
        .foregroundStyle(AppTheme.accentGold)
        .padding(.horizontal, compact ? 8 : 10)
        .padding(.vertical, compact ? 3 : 5)
        .background(
            Capsule()
                .fill(AppTheme.accentGold.opacity(0.16))
        )
        .overlay(
            Capsule()
                .strokeBorder(AppTheme.accentGold.opacity(0.6), lineWidth: 1)
        )
        .accessibilityLabel("Pro subscriber")
    }
}

#Preview {
    HStack {
        PremiumBadgeView()
        PremiumBadgeView(compact: true)
    }
    .padding(40)
}