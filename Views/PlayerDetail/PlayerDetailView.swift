//
//  PlayerDetailView.swift
//  FootyComparePro
//

import SwiftUI

/// Full player profile presented as a large sheet.
struct PlayerDetailView: View {

    let playerID: String

    @Environment(AppContainer.self) private var container
    @Environment(\.dismiss) private var dismiss
    @State private var appearID = UUID()

    var body: some View {
        Group {
            if let player = container.playerDetailViewModel.player {
                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        PlayerHeaderView(player: player)
                        AttributeGroupsView(player: player)
                        HStack(alignment: .top, spacing: 22) {
                            PlayerStatsView(player: player)
                                .frame(maxWidth: .infinity)
                            PlayerInsightsView(player: player)
                                .frame(width: 300)
                        }
                        PlayerHistoryView(player: player)
                        relatedSection(player: player)
                    }
                    .padding(26)
                }
                .background(AppTheme.appBackground)
                .navigationTitle(player.displayName)
            } else {
                EmptyStateView(
                    icon: "person.crop.circle.badge.questionmark",
                    title: "Player not found",
                    message: "This player may have been deleted."
                )
            }
        }
        .frame(minWidth: 1000, minHeight: 720)
        .onAppear {
            container.playerDetailViewModel.show(playerID: playerID)
            appearID = UUID()
        }
        .task(id: appearID) {
            await container.playerDetailViewModel.loadPlayerIfNeeded(playerID: playerID)
        }
    }

    // MARK: - Related players

    private func relatedSection(player: Player) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeaderView(
                title: "Similar Players",
                subtitle: "Profiles with comparable attributes and positions."
            )

            let related = container.playerDetailViewModel.relatedPlayers
            if related.isEmpty {
                Text("No comparable profiles found.")
                    .secondaryLabelStyle()
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 14) {
                        ForEach(related) { relatedPlayer in
                            Button {
                                container.playerDetailViewModel.show(playerID: relatedPlayer.id)
                            } label: {
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        Image(systemName: relatedPlayer.profileSymbolName)
                                            .foregroundStyle(Color(hex: relatedPlayer.clubColorHex))
                                        Spacer()
                                        RatingBadgeView(rating: relatedPlayer.overallRating, size: .small)
                                    }
                                    Text(relatedPlayer.displayName)
                                        .font(.headline)
                                        .foregroundStyle(AppTheme.primaryText)
                                    Text("\(relatedPlayer.positionAbbreviation) · \(relatedPlayer.club)")
                                        .font(.caption)
                                        .foregroundStyle(AppTheme.secondaryText)
                                }
                                .padding(12)
                                .frame(width: 190, alignment: .leading)
                                .cardSurface(cornerRadius: 14)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }
}