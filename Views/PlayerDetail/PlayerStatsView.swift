//
//  PlayerStatsView.swift
//  FootyComparePro
//

import Charts
import SwiftUI

/// Six attribute cards plus charts for the profile.
struct PlayerStatsView: View {

    let player: Player

    private var attributes: [PlayerAttribute] {
        player.primaryAttributes
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeaderView(
                title: "Key Attributes",
                subtitle: "Six core attributes that define this profile."
            )

            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: 150, maximum: 210), spacing: 12)],
                spacing: 12
            ) {
                ForEach(attributes) { attribute in
                    AttributeStatCard(attribute: attribute)
                }
                if player.isGoalkeeper {
                    AttributeStatCard(
                        attribute: PlayerAttribute(key: .goalkeeping, value: player.goalkeeping)
                    )
                }
            }

            SectionHeaderView(
                title: "Overall vs Potential",
                subtitle: "Current level against projected ceiling."
            )

            overallPotentialChart

            if player.isGoalkeeper {
                SectionHeaderView(
                    title: "Goalkeeping",
                    subtitle: "Specialist rating shown separately for keepers."
                )
                AttributeStatCard(
                    attribute: PlayerAttribute(key: .goalkeeping, value: player.goalkeeping)
                )
                .frame(maxWidth: 260)
            }
        }
        .accessibilityElement(children: .contain)
    }

    // MARK: - Overall vs potential chart

    private var overallPotentialChart: some View {
        Chart {
            BarMark(
                x: .value("Type", "Overall"),
                y: .value("Rating", player.overallRating)
            )
            .foregroundStyle(AppTheme.accentBlue)
            .cornerRadius(6)

            BarMark(
                x: .value("Type", "Potential"),
                y: .value("Rating", player.potentialRating)
            )
            .foregroundStyle(AppTheme.accentGold)
            .cornerRadius(6)
        }
        .chartXAxis {
            AxisMarks { _ in
                AxisValueLabel()
                    .foregroundStyle(AppTheme.secondaryText)
            }
        }
        .chartYScale(domain: 0...99)
        .chartYAxis {
            AxisMarks(position: .leading) { value in
                AxisGridLine()
                    .foregroundStyle(AppTheme.chartGridColor)
                AxisValueLabel()
                    .foregroundStyle(AppTheme.secondaryText)
            }
        }
        .frame(height: 180)
        .padding(14)
        .cardSurface(cornerRadius: 14)
        .accessibilityLabel("Overall \(player.overallRating), potential \(player.potentialRating)")
    }
}

/// One attribute card: icon, name, value, category and progress bar.
struct AttributeStatCard: View {

    let attribute: PlayerAttribute

    private var category: RatingCategory {
        RatingCategory.category(for: attribute.value)
    }

    private var color: Color {
        AppTheme.color(for: attribute.value)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: attribute.key.symbolName)
                    .font(.title3)
                    .foregroundStyle(color)
                    .accessibilityHidden(true)
                Text(attribute.key.displayName)
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(AppTheme.primaryText)
                Spacer()
                Text("\(attribute.value)")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(color)
                    .accessibilityHidden(true)
            }

            StatBarView(value: attribute.value, color: color)

            HStack {
                Text(category.title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(color)
                Spacer()
                Text(category.rangeDescription)
                    .font(.caption2)
                    .foregroundStyle(AppTheme.secondaryText)
            }
        }
        .padding(12)
        .cardSurface(cornerRadius: 14)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(attribute.key.displayName)")
        .accessibilityValue("\(attribute.value), \(category.title)")
        .platformHelp(category.detailDescription)
    }
}

#Preview {
    PlayerStatsView(player: .sample())
        .frame(width: 700)
        .padding(40)
}