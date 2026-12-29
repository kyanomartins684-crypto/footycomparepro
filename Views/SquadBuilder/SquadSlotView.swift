//
//  SquadSlotView.swift
//  FootyComparePro
//

import SwiftUI

/// One slot on the pitch. Empty slots show their position label; filled slots
/// show the assigned player's initials and rating. Accepts dropped players.
struct SquadSlotView: View {

    let slot: SquadSlot
    let player: Player?
    let isSelected: Bool
    let onSelect: () -> Void
    let onRemove: () -> Void
    let onDrop: (String) -> Void

    var body: some View {
        Button(action: onSelect) {
            ZStack {
                Circle()
                    .fill(fillColor)
                Circle()
                    .strokeBorder(borderColor, lineWidth: isSelected ? 2.5 : 1.5)

                if let player {
                    VStack(spacing: 1) {
                        Text(player.initials)
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundStyle(AppTheme.primaryText)
                        Text("\(player.overallRating)")
                            .font(.system(size: 9, weight: .bold, design: .rounded))
                            .foregroundStyle(AppTheme.color(for: player.overallRating))
                    }
                } else {
                    Text(slot.title)
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.secondaryText)
                }
            }
            .frame(width: 44, height: 44)
            .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .platformHelp(slotHelp)
        .contextMenu {
            if player != nil {
                Button {
                    onRemove()
                } label: {
                    Label("Remove Player", systemImage: "person.fill.badge.minus")
                }
            }
            Button {
                onSelect()
            } label: {
                Label(player == nil ? "Choose Player…" : "Replace Player…",
                      systemImage: "person.crop.circle.badge.plus")
            }
        }
        .dropDestination(for: String.self) { playerIDs, _ in
            guard let id = playerIDs.first else { return false }
            onDrop(id)
            return true
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(slotHelp)
    }

    private var fillColor: Color {
        if let player {
            Color(hex: player.clubColorHex).opacity(0.30)
        } else {
            AppTheme.cardBackground
        }
    }

    private var borderColor: Color {
        if isSelected {
            AppTheme.accentBlue
        } else if let player {
            Color(hex: player.clubColorHex)
        } else {
            AppTheme.separatorColor
        }
    }

    private var slotHelp: String {
        if let player {
            "\(slot.title): \(player.displayName)"
        } else {
            "\(slot.title) slot — choose a player"
        }
    }
}