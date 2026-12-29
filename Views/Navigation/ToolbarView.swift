//
//  ToolbarView.swift
//  FootyComparePro
//

import SwiftUI

/// The window toolbar: global search, sort menu, grid/list toggle, quick
/// compare, favorite, export and settings.
struct ToolbarView: View {

    @Environment(AppContainer.self) private var container
    @FocusState private var isSearchFocused: Bool

    var body: some View {
        @Bindable var appState = container.appState

        HStack(spacing: 10) {
            // Global search (⌘F)
            SearchFieldView(
                text: $appState.globalSearchText,
                placeholder: "Search players, clubs, leagues…",
                focus: $isSearchFocused
            )
            .frame(width: 240)
            .platformHelp("Search the player database")

            Button {
                isSearchFocused = true
            } label: {
                Label("Find", systemImage: "magnifyingglass")
            }
            .keyboardShortcut("f", modifiers: .command)
            .labelStyle(.iconOnly)
            .platformHelp("Focus search (⌘F)")

            Divider()
                .frame(height: 18)

            switch appState.selectedSection {
            case .home, .favorites:
                sortMenu
                viewToggle
                Divider()
                    .frame(height: 18)
            default:
                EmptyView()
            }

            Button {
                appState.selectedSection = .compare
            } label: {
                Label("Compare", systemImage: "arrow.left.arrow.right")
            }
            .platformHelp("Open Compare (⌘⇧C)")

            if appState.selectedSection == .home, let player = container.homeViewModel.selectedPlayer {
                favoriteButton(for: player)
                Button {
                    container.homeViewModel.exportSelectedPlayer()
                } label: {
                    Label("Export", systemImage: "square.and.arrow.up")
                }
                .platformHelp("Export player summary (⌘E)")
            }

            Button {
                appState.selectedSection = .settings
            } label: {
                Label("Settings", systemImage: "gearshape.fill")
            }
            .platformHelp("Open Settings (⌘,)")
        }
        .labelStyle(.titleAndIcon)
    }

    // MARK: - Sort + view mode

    @ViewBuilder
    private var sortMenu: some View {
        switch container.appState.selectedSection {
        case .home:
            @Bindable var home = container.homeViewModel
            Picker("Sort", selection: $home.sortOption) {
                ForEach(PlayerSortOption.allCases) { option in
                    Label(option.title, systemImage: option.symbolName)
                        .tag(option)
                }
            }
            .pickerStyle(.menu)
            .labelsHidden()
            .platformHelp("Sort players")
        case .favorites:
            @Bindable var favorites = container.favoritesViewModel
            Picker("Sort", selection: $favorites.sortOption) {
                ForEach(PlayerSortOption.allCases) { option in
                    Label(option.title, systemImage: option.symbolName)
                        .tag(option)
                }
            }
            .pickerStyle(.menu)
            .labelsHidden()
            .platformHelp("Sort favorites")
        default:
            EmptyView()
        }
    }

    @ViewBuilder
    private var viewToggle: some View {
        switch container.appState.selectedSection {
        case .home:
            @Bindable var home = container.homeViewModel
            Picker("View", selection: $home.viewMode) {
                Image(systemName: PlayerViewMode.grid.symbolName).tag(PlayerViewMode.grid)
                Image(systemName: PlayerViewMode.list.symbolName).tag(PlayerViewMode.list)
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .platformHelp("Toggle grid / list")
        case .favorites:
            @Bindable var favorites = container.favoritesViewModel
            Picker("View", selection: $favorites.viewMode) {
                Image(systemName: PlayerViewMode.grid.symbolName).tag(PlayerViewMode.grid)
                Image(systemName: PlayerViewMode.list.symbolName).tag(PlayerViewMode.list)
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .platformHelp("Toggle grid / list")
        default:
            EmptyView()
        }
    }

    // MARK: - Favorite

    private func favoriteButton(for player: Player) -> some View {
        let isFavorite = container.favoritesService.isFavorite(playerID: player.id)
        return Button {
            container.homeViewModel.toggleFavorite(player)
        } label: {
            Label(isFavorite ? "Unfavorite" : "Favorite",
                  systemImage: isFavorite ? "star.fill" : "star")
        }
        .platformHelp(isFavorite ? "Remove from favorites" : "Add to favorites")
        .foregroundStyle(isFavorite ? AppTheme.accentGold : AppTheme.primaryText)
    }
}