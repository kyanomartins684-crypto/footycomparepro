//
//  CustomPlayersView.swift
//  FootyComparePro
//

import SwiftUI

/// Custom player library. Creating, editing and deleting is Pro-only; free
/// users see a preview and a paywall prompt.
struct CustomPlayersView: View {

    @Environment(AppContainer.self) private var container

    var body: some View {
        let isPremium = container.subscriptionManager.isPremium
        let players = container.playerRepository.customPlayers

        VStack(alignment: .leading, spacing: 16) {
            header(isPremium: isPremium, count: players.count)

            if players.isEmpty {
                EmptyStateView(
                    icon: "person.crop.circle.badge.plus",
                    title: isPremium ? "No custom players yet" : "Create your own players",
                    message: isPremium
                        ? "Design your dream signings, edit attributes and add them to the database."
                        : "The custom player editor is a Pro feature. Create unlimited players with full attribute control.",
                    actionTitle: isPremium ? "Create Player" : "Unlock with Pro",
                    action: {
                        if isPremium {
                            container.appState.isCreatingCustomPlayer = true
                        } else {
                            container.appState.isShowingPaywall = true
                        }
                    }
                )
                .frame(maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVGrid(
                        columns: [GridItem(.adaptive(minimum: 230, maximum: 290), spacing: 16)],
                        spacing: 16
                    ) {
                        ForEach(players) { player in
                            PlayerCardView(player: player)
                        }
                    }
                }
            }
        }
        .padding(24)
        .onAppear {
            container.playerRepository.refreshCustomPlayers()
            container.homeViewModel.refreshCountsIfNeeded()
        }
        .confirmationDialog(
            "Delete this player?",
            isPresented: Binding(
                get: { container.customPlayerViewModel.pendingDeletionPlayer != nil },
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
            Text("This permanently removes the player from your database.")
        }
    }

    // MARK: - Header

    private func header(isPremium: Bool, count: Int) -> some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 10) {
                    Text("Custom Players")
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(AppTheme.primaryText)
                    if isPremium {
                        PremiumBadgeView(compact: true)
                    } else {
                        Label("PRO FEATURE", systemImage: "crown.fill")
                            .font(.caption2.weight(.heavy))
                            .foregroundStyle(AppTheme.accentGold)
                    }
                }
                Text("Design your own players and bring them into the database.")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
            }
            Spacer()

            if isPremium {
                Button {
                    container.appState.isCreatingCustomPlayer = true
                } label: {
                    Label("Create Player", systemImage: "plus.circle.fill")
                }
                .keyboardShortcut("n", modifiers: .command)
                .platformHelp("Create a custom player (⌘N)")
            } else {
                Button {
                    container.appState.isShowingPaywall = true
                } label: {
                    Label("Unlock Custom Players", systemImage: "lock.fill")
                }
            }
        }
    }
}