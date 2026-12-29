//
//  AttributeGroupsView.swift
//  FootyComparePro
//
//  Football Manager style attribute groups for the player profile.
//  Only attributes that exist in the dataset are shown. There are no
//  mental attributes, match minutes, goals or assists in the data, so the
//  view says so instead of inventing numbers.
//

import SwiftUI

struct AttributeGroupsView: View {

    let player: Player

    private struct Group: Identifiable {
        let id: String
        let title: String
        let attributes: [PlayerAttribute]
    }

    private var groups: [Group] {
        var list: [Group] = [
            Group(
                id: "technical",
                title: "Technical",
                attributes: [
                    PlayerAttribute(key: .shooting, value: player.shooting),
                    PlayerAttribute(key: .passing, value: player.passing),
                    PlayerAttribute(key: .dribbling, value: player.dribbling)
                ]
            ),
            Group(
                id: "physical",
                title: "Physical",
                attributes: [
                    PlayerAttribute(key: .pace, value: player.pace),
                    PlayerAttribute(key: .physical, value: player.physical),
                    PlayerAttribute(key: .defending, value: player.defending)
                ]
            )
        ]
        if player.isGoalkeeper {
            list.append(
                Group(
                    id: "goalkeeping",
                    title: "Goalkeeping",
                    attributes: [PlayerAttribute(key: .goalkeeping, value: player.goalkeeping)]
                )
            )
        }
        return list
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeaderView(
                title: "Attribute Groups",
                subtitle: "Colour coded: green is good, amber is medium, red is weak."
            )

            HStack(alignment: .top, spacing: 12) {
                ForEach(groups) { group in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(group.title)
                            .font(.callout.weight(.semibold))
                            .foregroundStyle(AppTheme.primaryText)
                        ForEach(group.attributes) { attribute in
                            AttributeGroupBar(attribute: attribute)
                        }
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .cardSurface(cornerRadius: 14)
                }
            }

            HonestNoteView(
                text: "The database has no mental attributes, match minutes, goals or assists for these players. Those numbers are not shown here because they are not in the data. The Recent Form chart on this page is an estimate derived from attributes, and it is labelled as an estimate."
            )
        }
    }
}

struct AttributeGroupBar: View {

    let attribute: PlayerAttribute

    private var color: Color {
        colour(for: attribute.value)
    }

    /// Green is good (80+), amber is medium (60-79), red is weak (below 60).
    private func colour(for value: Int) -> Color {
        switch value {
        case 80...: AppTheme.accentGreen
        case 60..<80: AppTheme.accentGold
        default: AppTheme.accentRed
        }
    }

    var body: some View {
        HStack(spacing: 8) {
            Text(attribute.key.displayName)
                .font(.caption)
                .foregroundStyle(AppTheme.secondaryText)
                .frame(width: 66, alignment: .leading)
                .lineLimit(1)
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(AppTheme.separatorColor.opacity(0.35))
                    Capsule()
                        .fill(color)
                        .frame(width: max(4, geometry.size.width * CGFloat(attribute.value) / 99.0))
                }
            }
            .frame(height: 7)
            Text("\(attribute.value)")
                .font(.caption.weight(.bold))
                .monospacedDigit()
                .foregroundStyle(color)
                .frame(width: 24, alignment: .trailing)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(attribute.key.displayName) \(attribute.value) out of 99")
    }
}
