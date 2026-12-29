//
//  PlayerGridView.swift
//  FootyComparePro
//

import SwiftUI

/// Lazy grid of player cards.
struct PlayerGridView: View {

    let players: [Player]
    let selectedID: String?
    let onSelect: (Player) -> Void

    private static let columns: [GridItem] = [
        GridItem(.adaptive(minimum: 230, maximum: 290), spacing: 16)
    ]

    var body: some View {
        LazyVGrid(columns: Self.columns, alignment: .leading, spacing: 16) {
            ForEach(players) { player in
                PlayerCardView(player: player)
                    .overlay(alignment: .topLeading) {
                        if player.id == selectedID {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .strokeBorder(AppTheme.accentBlue, lineWidth: 2.5)
                                .padding(3)
                                .allowsHitTesting(false)
                                .accessibilityHidden(true)
                        }
                    }
                    .onTapGesture {
                        onSelect(player)
                    }
            }
        }
        .accessibilityLabel("Player grid")
    }
}