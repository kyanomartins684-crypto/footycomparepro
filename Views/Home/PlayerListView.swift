//
//  PlayerListView.swift
//  FootyComparePro
//

import SwiftUI

/// Full-width table of players with all major stat columns.
struct PlayerListView: View {

    let players: [Player]
    let selectedID: String?
    let onSelect: (Player) -> Void

    @Environment(AppContainer.self) private var container

    private var tableSelection: Binding<String?> {
        Binding(
            get: { selectedID },
            set: { newValue in
                if let id = newValue, let player = players.first(where: { $0.id == id }) {
                    onSelect(player)
                }
            }
        )
    }

    var body: some View {
        Table(players, selection: tableSelection) {
            nameColumn
            clubColumn
            positionColumn
            ageColumn
            overallColumn
            paceColumn
            shootingColumn
            passingColumn
            dribblingColumn
            defendingColumn
        }
        .tableStyle(.inset)
        .accessibilityLabel("Player database table")
    }

    // MARK: - Columns (split up so the type checker stays fast)

    private var nameColumn: some TableColumnContent<Player, Never> {
        TableColumn("Name") { player in
            HStack(spacing: 8) {
                PlayerAvatarView(player: player, size: 18)
                Text(player.displayName)
                    .fontWeight(.medium)
                if container.favoritesService.isFavorite(playerID: player.id) {
                    Image(systemName: "star.fill")
                        .font(.caption)
                        .foregroundStyle(AppTheme.accentGold)
                        .accessibilityLabel("Favorite")
                }
            }
            .contextMenu { PlayerListRowContextMenu(player: player) }
        }
    }

    private var clubColumn: some TableColumnContent<Player, Never> {
        TableColumn("Club") { player in
            Text(player.club)
                .foregroundStyle(AppTheme.secondaryText)
                .contextMenu { PlayerListRowContextMenu(player: player) }
        }
    }

    private var positionColumn: some TableColumnContent<Player, Never> {
        TableColumn("Position") { player in
            Text(player.positionAbbreviation)
                .fontWeight(.semibold)
                .contextMenu { PlayerListRowContextMenu(player: player) }
        }
    }

    private var ageColumn: some TableColumnContent<Player, Never> {
        TableColumn("Age") { player in
            Text("\(player.age)")
                .contextMenu { PlayerListRowContextMenu(player: player) }
        }
        .width(40)
    }

    private var overallColumn: some TableColumnContent<Player, Never> {
        TableColumn("Overall") { player in
            RatingBadgeView(rating: player.overallRating, size: .small)
                .contextMenu { PlayerListRowContextMenu(player: player) }
        }
        .width(52)
    }

    private func statColumn(_ title: String, width: CGFloat, value: @escaping (Player) -> Int) -> some TableColumnContent<Player, Never> {
        TableColumn(title) { player in
            Text("\(value(player))")
                .foregroundStyle(statColor(value(player)))
                .contextMenu { PlayerListRowContextMenu(player: player) }
        }
        .width(width)
    }

    private var paceColumn: some TableColumnContent<Player, Never> {
        statColumn("Pace", width: 44) { $0.pace }
    }

    private var shootingColumn: some TableColumnContent<Player, Never> {
        statColumn("Shooting", width: 56) { $0.shooting }
    }

    private var passingColumn: some TableColumnContent<Player, Never> {
        statColumn("Passing", width: 56) { $0.passing }
    }

    private var dribblingColumn: some TableColumnContent<Player, Never> {
        statColumn("Dribbling", width: 64) { $0.dribbling }
    }

    private var defendingColumn: some TableColumnContent<Player, Never> {
        statColumn("Defending", width: 66) { $0.defending }
    }

    private func statColor(_ value: Int) -> Color {
        AppTheme.attributeColor(value)
    }
}

/// Shared context menu for table rows.
struct PlayerListRowContextMenu: View {

    let player: Player

    @Environment(AppContainer.self) private var container

    var body: some View {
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