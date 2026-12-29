//
//  HomeView.swift
//  FootyComparePro

import SwiftUI

/// The Player Database dashboard.
struct HomeView: View {

    @Environment(AppContainer.self) private var container

    var body: some View {
        let viewModel = container.homeViewModel
        let players = viewModel.filteredPlayers

        HStack(alignment: .top, spacing: 0) {
            FilterSidebarView()
                .frame(width: 270)
                .frame(maxHeight: .infinity, alignment: .top)
                .background(AppTheme.sidebarBackground.opacity(0.5))

            Divider()

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    header
                    summaryCards
                    if let featured = viewModel.featuredPlayer {
                        FeaturedPlayerView(player: featured)
                    }
                    controlsRow(resultCount: players.count)
                    content(players: players)
                }
                .padding(24)
            }
            .frame(minHeight: 320)
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Player Database")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(AppTheme.primaryText)
                Text("Scout talent, compare attributes, and build your perfect squad.")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
            }
            Spacer()
            HStack(spacing: 8) {
                HeaderBadge(
                    symbol: "person.3.fill",
                    text: "\(container.homeViewModel.allPlayers.count) players"
                )
                HeaderBadge(
                    symbol: "building.2.fill",
                    text: "\(container.playerRepository.clubs.count) clubs"
                )
                if container.subscriptionManager.isPremium {
                    PremiumBadgeView()
                }
            }
        }
    }

    // MARK: - Summary cards

    private var summaryCards: some View {
        let viewModel = container.homeViewModel
        return HStack(spacing: 14) {
            SummaryStatCard(
                title: "Total Players",
                value: viewModel.allPlayers.count,
                icon: "person.3.fill",
                color: AppTheme.accentBlue
            )
            SummaryStatCard(
                title: "Favorites",
                value: viewModel.favoriteCount,
                icon: "star.fill",
                color: AppTheme.accentGold
            )
            SummaryStatCard(
                title: "Saved Comparisons",
                value: viewModel.savedComparisonCount,
                icon: "clock.arrow.circlepath",
                color: AppTheme.accentGreen
            )
            SummaryStatCard(
                title: "Custom Players",
                value: viewModel.customPlayerCount,
                icon: "person.crop.circle.badge.plus",
                color: AppTheme.accentOrange
            )
        }
    }

    // MARK: - Controls

    private func controlsRow(resultCount: Int) -> some View {
        @Bindable var appState = container.appState
        let viewModel = container.homeViewModel

        return HStack(spacing: 12) {
            Button {
                appState.showFiltersInspector.toggle()
            } label: {
                Label(appState.showFiltersInspector ? "Hide Filters" : "Show Filters",
                      systemImage: "line.3.horizontal.decrease.circle")
            }
            .platformHelp("Toggle the filter inspector")

            Text("\(resultCount) \(resultCount == 1 ? "player" : "players") found")
                .font(.callout)
                .foregroundStyle(AppTheme.secondaryText)

            Spacer()

            if viewModel.hasActiveFilters {
                Button("Clear All Filters") {
                    viewModel.clearFilters()
                }
                .buttonStyle(.bordered)
            }
        }
    }

    // MARK: - Content

    @ViewBuilder
    private func content(players: [Player]) -> some View {
        let viewModel = container.homeViewModel

        if let error = viewModel.loadErrorIfAny {
            VStack(spacing: 16) {
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 40))
                    .foregroundStyle(AppTheme.accentOrange)
                Text(error.errorDescription ?? "The database could not be loaded.")
                    .font(.headline)
                    .foregroundStyle(AppTheme.primaryText)
                    .multilineTextAlignment(.center)
                Text(error.recoverySuggestion ?? "")
                    .font(.callout)
                    .foregroundStyle(AppTheme.secondaryText)
                Button("Try Again") {
                    container.playerRepository.retryLoading()
                }
                .buttonStyle(.borderedProminent)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 60)
        } else if viewModel.allPlayers.isEmpty {
            LoadingView(title: "Loading player database…")
                .frame(height: 320)
        } else if players.isEmpty {
            EmptyStateView(
                icon: "magnifyingglass",
                title: "No players match",
                message: "Try a different search term, or clear the active filters.",
                actionTitle: "Clear Filters",
                action: { viewModel.clearFilters() }
            )
            .frame(height: 320)
        } else if viewModel.viewMode == .grid {
            PlayerGridView(
                players: players,
                selectedID: viewModel.selectedPlayerID
            ) { player in
                viewModel.selectedPlayerID = player.id
            }
        } else {
            PlayerListView(
                players: players,
                selectedID: viewModel.selectedPlayerID
            ) { player in
                viewModel.selectedPlayerID = player.id
            }
        }
    }
}

/// Small stat card used in the summary row.
struct SummaryStatCard: View {

    let title: String
    let value: Int
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
                .frame(width: 38, height: 38)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(color.opacity(0.14))
                )
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 1) {
                Text("\(value)")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(AppTheme.primaryText)
                    .contentTransition(.numericText())
                Text(title)
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface(cornerRadius: 14)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title)")
        .accessibilityValue("\(value)")
    }
}

#Preview {
    HomeView()
        .frame(width: 1100, height: 800)
        .background(AppTheme.appBackground)
}
