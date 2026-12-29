//
//  PlayerHeaderView.swift
//  FootyComparePro
//

import SwiftUI

/// Large identity panel at the top of the player profile.
struct PlayerHeaderView: View {

    let player: Player

    @Environment(AppContainer.self) private var container

    var body: some View {
        HStack(spacing: 24) {
            // Icon
            ZStack {
                Circle()
                    .fill(Color(hex: player.clubColorHex).opacity(0.25))
                Circle()
                    .strokeBorder(Color(hex: player.clubColorHex), lineWidth: 3)
                PlayerProfileImageView(player: player, size: CGSize(width: 124, height: 124))
                    .overlay(
                        Circle()
                            .strokeBorder(Color(hex: player.clubColorHex), lineWidth: 3)
                    )
            }
            .frame(width: 124, height: 124)
            .accessibilityHidden(true)

            // Identity
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 10) {
                    Text(player.displayName)
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(AppTheme.primaryText)
                        .lineLimit(1)
                    if player.isCustomPlayer {
                        Text("CUSTOM")
                            .font(.caption2.weight(.heavy))
                            .tracking(1)
                            .foregroundStyle(AppTheme.accentOrange)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Capsule().fill(AppTheme.accentOrange.opacity(0.15)))
                    }
                }

                HStack(spacing: 8) {
                    Text(player.position.displayName)
                        .font(.headline)
                        .foregroundStyle(AppTheme.primaryText)
                    if let secondary = player.secondaryPosition {
                        Text("·")
                            .foregroundStyle(AppTheme.secondaryText)
                        Text(secondary.displayName)
                            .font(.subheadline)
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                    Text("·")
                        .foregroundStyle(AppTheme.secondaryText)
                    Text("#\(player.shirtNumber)")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color(hex: player.clubColorHex))
                }

                HStack(spacing: 8) {
                    Label(player.club, systemImage: "building.2.fill")
                        .lineLimit(1)
                    Text("·")
                        .foregroundStyle(AppTheme.secondaryText)
                    Text(player.league)
                        .lineLimit(1)
                }
                .font(.subheadline)
                .foregroundStyle(AppTheme.secondaryText)

                HStack(spacing: 14) {
                    Label("\(player.nationalityFlagEmoji) \(player.nationality)", systemImage: "globe")
                    Label("\(player.age) yrs", systemImage: "calendar")
                    Label(player.formattedHeight, systemImage: "ruler")
                    Label(player.formattedWeight, systemImage: "scalemass")
                    Label(player.preferredFoot, systemImage: "shoe.2")
                }
                .font(.callout)
                .foregroundStyle(AppTheme.secondaryText)
                .padding(.top, 2)
            }

            Spacer(minLength: 8)

            // Ratings + actions
            VStack(spacing: 14) {
                HStack(spacing: 18) {
                    VStack(spacing: 4) {
                        RatingBadgeView(rating: player.overallRating, size: .large)
                        Text("Overall")
                            .font(.caption)
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                    VStack(spacing: 4) {
                        RatingBadgeView(rating: player.potentialRating, size: .large)
                        Text("Potential")
                            .font(.caption)
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                }
                .accessibilityElement(children: .contain)

                HStack(spacing: 8) {
                    favoriteButton
                    Button {
                        container.playerDetailViewModel.openInCompare()
                    } label: {
                        Label("Compare", systemImage: "arrow.left.arrow.right")
                    }
                    Button {
                        container.playerDetailViewModel.exportSummary()
                    } label: {
                        Label("Export", systemImage: "square.and.arrow.up")
                    }
                    ShareLink(item: ExportService.playerSummaryText(player)) {
                        Label("Share", systemImage: "square.and.arrow.up.on.square")
                    }
                    if player.isCustomPlayer {
                        Button {
                            container.appState.editingPlayer = player
                        } label: {
                            Label("Edit", systemImage: "pencil")
                        }
                    }
                }
                .buttonStyle(.bordered)
                .labelStyle(.iconOnly)
                .platformHelp("Compare, export, share or edit this player")
            }
        }
        .padding(24)
        .elevatedCardSurface(cornerRadius: 20)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("\(player.displayName) profile header")
    }

    private var favoriteButton: some View {
        let isFavorite = container.playerDetailViewModel.isFavorite
        return Button {
            container.playerDetailViewModel.toggleFavorite()
        } label: {
            Image(systemName: isFavorite ? "star.fill" : "star")
                .foregroundStyle(isFavorite ? AppTheme.accentGold : AppTheme.primaryText)
        }
        .platformHelp(isFavorite ? "Remove from favorites" : "Add to favorites")
        .accessibilityLabel(isFavorite ? "Remove from favorites" : "Add to favorites")
    }
}

#Preview {
    PlayerHeaderView(player: .sample())
        .padding(40)
}