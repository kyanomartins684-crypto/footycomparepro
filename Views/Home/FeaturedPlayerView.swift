//
//  FeaturedPlayerView.swift
//  FootyComparePro

import SwiftUI

/// A hero card for a featured player on the home dashboard.
struct FeaturedPlayerView: View {

    let player: Player

    @Environment(AppContainer.self) private var container

    var body: some View {
        Button {
            container.openPlayerProfile(playerID: player.id)
        } label: {
            HStack(alignment: .top, spacing: 14) {
                PlayerAvatarView(player: player, size: 72)

                VStack(alignment: .leading, spacing: 4) {
                    Text(player.displayName)
                        .font(.title2.weight(.bold))
                        .foregroundStyle(AppTheme.primaryText)
                    Text(player.position.displayName + " · " + player.club)
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                    HStack(spacing: 6) {
                        RatingBadgeView(rating: player.overallRating, size: .medium)
                        Text("Featured")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(AppTheme.accentGold)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(
                                Capsule().fill(AppTheme.accentGold.opacity(0.16))
                            )
                    }
                }
                Spacer()
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardSurface(cornerRadius: 16)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Featured player \(player.displayName), \(player.overallRating)")
    }
}

#Preview {
    FeaturedPlayerView(player: .sample())
        .padding()
        .background(AppTheme.appBackground)
}
