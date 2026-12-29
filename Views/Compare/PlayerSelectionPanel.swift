//
//  PlayerSelectionPanel.swift
//  FootyComparePro
//

import SwiftUI

/// One comparison slot (A or B). Shows a choose button when empty, or the
/// player's identity when filled. Accepts drag-and-drop of player IDs.
struct PlayerSelectionPanel: View {

    let slot: CompareSlot
    let player: Player?
    let onChoose: () -> Void
    let onRemove: () -> Void

    @Environment(AppContainer.self) private var container

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Text(slot.title)
                    .font(.headline)
                    .foregroundStyle(AppTheme.primaryText)
                Spacer()
                if player != nil {
                    Button {
                        onRemove()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                    .buttonStyle(.plain)
                    .platformHelp("Clear this slot")
                    .accessibilityLabel("Clear \(slot.title)")
                }
            }

            if let player {
                HStack(spacing: 14) {
                    ZStack {
                        PlayerAvatarView(player: player, size: 64)
                    }
                    .frame(width: 64, height: 64)
                    .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: 3) {
                        Text(player.displayName)
                            .font(.title3.weight(.bold))
                            .foregroundStyle(AppTheme.primaryText)
                            .lineLimit(1)
                        Text("\(player.position.displayName) · #\(player.shirtNumber)")
                            .font(.callout)
                            .foregroundStyle(AppTheme.secondaryText)
                            .lineLimit(1)
                        Text("\(player.nationalityFlagEmoji) \(player.club)")
                            .font(.callout)
                            .foregroundStyle(AppTheme.secondaryText)
                            .lineLimit(1)
                        Text(player.league)
                            .font(.caption)
                            .foregroundStyle(AppTheme.secondaryText)
                            .lineLimit(1)
                    }

                    Spacer(minLength: 4)

                    RatingBadgeView(rating: player.overallRating, size: .medium)
                }
                .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardSurface(cornerRadius: 14)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(slot.title): \(player.displayName), overall \(player.overallRating)")
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "person.crop.circle.badge.plus")
                        .font(.system(size: 34))
                        .foregroundStyle(AppTheme.secondaryText)
                        .accessibilityHidden(true)
                    Text("No player selected")
                        .font(.callout)
                        .foregroundStyle(AppTheme.secondaryText)
                    Button("Choose Player…", action: onChoose)
                        .buttonStyle(.borderedProminent)
                        .tint(AppTheme.accentBlue)
                    Text("or drag a player card here")
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryText)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(
                            AppTheme.separatorColor,
                            style: StrokeStyle(lineWidth: 1.5, dash: [6, 5])
                        )
                )
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, minHeight: 150)
        .cardSurface(cornerRadius: 16)
        .dropDestination(for: String.self) { playerIDs, _ in
            guard let id = playerIDs.first,
                  let dropped = container.playerRepository.player(id: id) else {
                return false
            }
            container.compareViewModel.pickerTarget = slot
            container.compareViewModel.selectPlayer(dropped)
            return true
        }
    }
}

#Preview {
    HStack {
        PlayerSelectionPanel(slot: .a, player: nil, onChoose: {}, onRemove: {})
        PlayerSelectionPanel(slot: .b, player: .sample(), onChoose: {}, onRemove: {})
    }
    .padding(40)
    .frame(width: 800)
}