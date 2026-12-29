//
//  FavoritesView.swift
//  FootyComparePro
//

import SwiftUI

/// The favorites screen.
struct FavoritesView: View {

    @Environment(AppContainer.self) private var container

    var body: some View {
        @Bindable var viewModel = container.favoritesViewModel

        VStack(alignment: .leading, spacing: 16) {
            header

            if viewModel.favorites.isEmpty {
                EmptyStateView(
                    icon: "star",
                    title: "No favorites yet",
                    message: "Click the star on any player — in the database, a profile or a context menu — to keep them here for quick access.",
                    actionTitle: "Browse Players",
                    action: { container.appState.selectedSection = .home }
                )
                .frame(maxHeight: .infinity)
            } else if viewModel.viewMode == .grid {
                ScrollView {
                    LazyVGrid(
                        columns: [GridItem(.adaptive(minimum: 230, maximum: 290), spacing: 16)],
                        spacing: 16
                    ) {
                        ForEach(viewModel.favorites) { player in
                            PlayerCardView(player: player)
                        }
                    }
                }
            } else {
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(viewModel.favorites) { player in
                            FavoriteListRow(player: player)
                        }
                    }
                }
            }
        }
        .padding(24)
        .onAppear {
            viewModel.refresh()
            container.homeViewModel.refreshCountsIfNeeded()
        }
        .fileExporter(
            isPresented: $viewModel.isExportingCSV,
            document: viewModel.exportDocument,
            contentType: .commaSeparatedText,
            defaultFilename: "favorites"
        ) { _ in }
    }

    // MARK: - Header

    private var header: some View {
        let viewModel = container.favoritesViewModel
        return HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 10) {
                    Text("Favorites")
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(AppTheme.primaryText)
                    Text("\(viewModel.count)")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(AppTheme.secondaryText)
                }
                Text("Your shortlist of players worth watching.")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
            }
            Spacer()
            Button {
                viewModel.prepareBulkExport()
            } label: {
                Label(viewModel.favorites.isEmpty ? "Export Favorites"
                        : "Export \(viewModel.favorites.count) Favorites",
                      systemImage: "square.and.arrow.up")
            }
            .platformHelp("Export favorites as CSV (Pro)")
            .disabled(viewModel.favorites.isEmpty)
        }
    }
}

/// One favorite in list mode with a remove button and context menu.
struct FavoriteListRow: View {

    let player: Player

    @Environment(AppContainer.self) private var container

    var body: some View {
        HStack(spacing: 12) {
            PlayerAvatarView(player: player, size: 26)

            VStack(alignment: .leading, spacing: 1) {
                Text(player.displayName)
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(AppTheme.primaryText)
                    .lineLimit(1)
                Text("\(player.position.displayName) · \(player.club) · \(player.league)")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
                    .lineLimit(1)
            }

            Spacer()

            RatingBadgeView(rating: player.overallRating, size: .small)

            Button {
                container.favoritesService.removeFavorite(playerID: player.id)
            } label: {
                Image(systemName: "star.slash")
                    .foregroundStyle(AppTheme.secondaryText)
            }
            .buttonStyle(.plain)
            .platformHelp("Remove from favorites")
            .accessibilityLabel("Remove \(player.displayName) from favorites")
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .cardSurface(cornerRadius: 12)
        .contentShape(Rectangle())
        .onTapGesture(count: 2) {
            container.openPlayerProfile(playerID: player.id)
        }
        .contextMenu {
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
            Button(role: .destructive) {
                container.favoritesService.removeFavorite(playerID: player.id)
            } label: {
                Label("Remove from Favorites", systemImage: "star.slash")
            }
            Button {
                _ = container.homeViewModel.addToSquad(player)
            } label: {
                Label("Add to Squad", systemImage: "person.3.fill")
            }
        }
        .draggable(player.id)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(player.displayName), favorite")
    }
}