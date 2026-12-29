//
//  PlayerCardView.swift
//  FootyComparePro
//

import SwiftUI

/// Desktop-sized player card for the grid. Draggable, with a rich context menu.
struct PlayerCardView: View {

    let player: Player

    @Environment(AppContainer.self) private var container

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                profileIcon
                    .frame(width: 52, height: 52)
                    .background(
                        Circle()
                            .fill(Color(hex: player.clubColorHex).opacity(0.22))
                    )
                    .overlay(
                        Circle()
                            .strokeBorder(Color(hex: player.clubColorHex), lineWidth: 2)
                    )

                Spacer()

                if container.settingsService.showRatingsInCards {
                    RatingBadgeView(rating: player.overallRating, size: .small)
                }
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(player.displayName)
                    .font(.headline)
                    .foregroundStyle(AppTheme.primaryText)
                    .lineLimit(1)
                Text("\(player.position.displayName) · \(player.club)")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
                    .lineLimit(1)
                Text("\(player.nationalityFlagEmoji) \(player.nationality) · \(player.age) yrs")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
                    .lineLimit(1)
            }

            if container.settingsService.showStatPreviewsInCards {
                VStack(spacing: 6) {
                    statRow(name: "Pace", value: player.pace)
                    statRow(name: "Shooting", value: player.shooting)
                    statRow(name: "Passing", value: player.passing)
                }
                .padding(.top, 2)
            }

            HStack {
                Label(player.positionAbbreviation, systemImage: "person.fill")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(AppTheme.secondaryText)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(
                        Capsule()
                            .fill(AppTheme.separatorColor.opacity(0.35))
                    )

                Spacer()

                if container.favoritesService.isFavorite(playerID: player.id) {
                    Image(systemName: "star.fill")
                        .font(.caption)
                        .foregroundStyle(AppTheme.accentGold)
                        .accessibilityLabel("Favorite")
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface(cornerRadius: 16)
        .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .onTapGesture {
            container.openPlayerProfile(playerID: player.id)
        }
        .contextMenu { contextMenuContent }
        .draggable(player.id)
        .confirmationDialog(
            "Delete \(player.displayName)?",
            isPresented: Binding(
                get: { container.customPlayerViewModel.pendingDeletionPlayer?.id == player.id },
                set: { if !$0 { container.customPlayerViewModel.cancelDelete() } }
            ),
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                container.customPlayerViewModel.confirmDelete()
            }
            Button("Cancel", role: .cancel) {
                container.customPlayerViewModel.cancelDelete()
            }
        } message: {
            Text("This permanently removes \(player.displayName) from your database. This cannot be undone.")
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(player.accessibilitySummary)
        .platformHelp(player.displayName)
    }

    // MARK: - Subviews

    private var profileIcon: some View {
        PlayerAvatarView(player: player, size: 52)
    }

    private func statRow(name: String, value: Int) -> some View {
        HStack(spacing: 8) {
            Text(name)
                .font(.caption2)
                .foregroundStyle(AppTheme.secondaryText)
                .frame(width: 58, alignment: .leading)
            StatBarView(value: value, color: AppTheme.attributeColor(value))
            Text("\(value)")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(AppTheme.primaryText)
                .frame(width: 22, alignment: .trailing)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(name) \(value)")
    }

    // MARK: - Context menu

    @ViewBuilder
    private var contextMenuContent: some View {
        Group {
            Button {
                container.openPlayerProfile(playerID: player.id)
            } label: {
                Label("View Profile", systemImage: "person.crop.circle")
            }

            Button {
                container.homeViewModel.presetCompare(player)
            } label: {
                Label("Compare With…", systemImage: "arrow.left.arrow.right")
            }

            Divider()

            if container.favoritesService.isFavorite(playerID: player.id) {
                Button {
                    container.homeViewModel.toggleFavorite(player)
                } label: {
                    Label("Remove from Favorites", systemImage: "star.slash")
                }
            } else {
                Button {
                    container.homeViewModel.toggleFavorite(player)
                } label: {
                    Label("Add to Favorites", systemImage: "star")
                }
            }

            Button {
                _ = container.homeViewModel.addToSquad(player)
            } label: {
                Label("Add to Squad", systemImage: "person.3.fill")
            }

            Button {
                container.homeViewModel.exportSelectedPlayer(player)
            } label: {
                Label("Export Player Summary", systemImage: "square.and.arrow.up")
            }

            if player.isCustomPlayer {
                Divider()
                Button {
                    container.appState.editingPlayer = player
                } label: {
                    Label("Edit Player", systemImage: "pencil")
                }
                Button(role: .destructive) {
                    container.customPlayerViewModel.requestDelete(player)
                } label: {
                    Label("Delete Player", systemImage: "trash")
                }
            }
        }
    }
}

#Preview {
    PlayerCardView(player: .sample())
        .frame(width: 240)
        .padding(40)
}