//
//  PlayerHistoryView.swift
//  FootyComparePro
//

import Charts
import SwiftUI

/// Fictional, deterministic "recent form" estimation and a season snapshot.
/// Everything is derived from the player's stats — clearly labeled as
/// estimated so it can never be mistaken for real data.
struct PlayerHistoryView: View {

    let player: Player

    /// One estimated form entry (0–5, like match ratings).
    struct FormEntry: Identifiable {
        let id: Int
        let label: String
        let value: Double
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeaderView(
                title: "Recent Form (Estimated)",
                subtitle: "Deterministic estimate derived from this profile — not real match data."
            )

            Chart(formEntries) { entry in
                BarMark(
                    x: .value("Match", entry.label),
                    y: .value("Rating", entry.value)
                )
                .foregroundStyle(AppTheme.accentBlue)
                .cornerRadius(4)
            }
            .chartYScale(domain: 0...5)
            .chartXAxis {
                AxisMarks { _ in
                    AxisValueLabel()
                        .foregroundStyle(AppTheme.secondaryText)
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading) { value in
                    AxisGridLine()
                        .foregroundStyle(AppTheme.chartGridColor)
                    AxisValueLabel()
                        .foregroundStyle(AppTheme.secondaryText)
                }
            }
            .frame(height: 150)
            .padding(14)
            .cardSurface(cornerRadius: 14)
            .accessibilityLabel("Estimated form over the last five matches")

            HStack(spacing: 14) {
                SeasonStatCard(title: "Appearances", value: "\(estimatedAppearances)", icon: "calendar")
                SeasonStatCard(title: "Goals", value: "\(estimatedGoals)", icon: "soccerball")
                SeasonStatCard(title: "Assists", value: "\(estimatedAssists)", icon: "arrow.up.right.circle.fill")
                if player.isGoalkeeper {
                    SeasonStatCard(title: "Clean Sheets", value: "\(estimatedCleanSheets)", icon: "shield.checkered")
                }
            }
        }
    }

    // MARK: - Deterministic estimation

    private var formEntries: [FormEntry] {
        let base = Double(player.overallRating) / 20.0
        let fixtures = ["vs Northbridge", "vs Port Aurora", "vs Rivergate", "vs Capital Lions", "vs Blue Harbor"]
        return fixtures.enumerated().map { index, fixture in
            // Deterministic wobble from the player's own stats.
            let variation = (Double((player.overallRating + player.pace + index * 7) % 10) - 4.5) * 0.22
            let value = min(5.0, max(2.0, base + variation))
            return FormEntry(id: index, label: fixture, value: value)
        }
    }

    private var estimatedAppearances: Int {
        max(1, (player.overallRating * 5) % 22 + 14)
    }

    private var estimatedGoals: Int {
        switch player.position.category {
        case .forward:
            max(0, player.shooting / 8 + (player.overallRating % 9))
        case .midfielder:
            max(0, player.shooting / 14)
        case .defender:
            player.overallRating % 4
        case .goalkeeper:
            0
        }
    }

    private var estimatedAssists: Int {
        switch player.position.category {
        case .forward:
            max(0, player.passing / 14)
        case .midfielder:
            max(0, player.passing / 10 + (player.overallRating % 6))
        case .defender:
            player.overallRating % 5
        case .goalkeeper:
            0
        }
    }

    private var estimatedCleanSheets: Int {
        player.isGoalkeeper ? max(1, player.goalkeeping / 6) : 0
    }
}

/// Small label/value card used in the season snapshot.
struct SeasonStatCard: View {

    let title: String
    let value: String
    let icon: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(AppTheme.accentBlue)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                Text(value)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(AppTheme.primaryText)
                Text(title)
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
            }
            Spacer(minLength: 0)
        }
        .padding(12)
        .frame(maxWidth: .infinity)
        .cardSurface(cornerRadius: 14)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    PlayerHistoryView(player: .sample())
        .frame(width: 700)
        .padding(40)
}