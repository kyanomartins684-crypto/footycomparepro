//
//  Per90Stats.swift
//  FootyComparePro
//
//  Per-90 statistics. These are only calculated when the player data has real
//  minutes, goals and assists. The app never fills missing numbers with
//  guessed values.
//

import Foundation
import SwiftUI

struct Per90Stats: Hashable, Sendable {
    let minutes: Int
    let goalsPer90: Double
    let assistsPer90: Double
    let contributionsPer90: Double

    init?(minutes: Int?, goals: Int?, assists: Int?) {
        guard let minutes, minutes > 0, let goals, let assists else { return nil }
        let scale = 90.0 / Double(minutes)
        self.minutes = minutes
        self.goalsPer90 = Double(goals) * scale
        self.assistsPer90 = Double(assists) * scale
        self.contributionsPer90 = Double(goals + assists) * scale
    }
}

/// Panel that shows per-90 stats for two players, or states clearly that the
/// bundled data set has no minutes played.
struct Per90Panel: View {

    let playerA: Player
    let playerB: Player

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeaderView(
                title: "Per 90 Minutes",
                subtitle: "Goals and assists per 90 minutes, from real minutes played."
            )

            if let a = playerA.per90Stats, let b = playerB.per90Stats {
                VStack(spacing: 0) {
                    row(
                        title: "Goals / 90",
                        valueA: a.goalsPer90,
                        valueB: b.goalsPer90
                    )
                    Divider().opacity(0.5)
                    row(
                        title: "Assists / 90",
                        valueA: a.assistsPer90,
                        valueB: b.assistsPer90
                    )
                    Divider().opacity(0.5)
                    row(
                        title: "Goal contributions / 90",
                        valueA: a.contributionsPer90,
                        valueB: b.contributionsPer90
                    )
                }
                .cardSurface(cornerRadius: 14)
            } else {
                Label(
                    "Per-90 stats need minutes played, goals and assists. The bundled data set does not include them, so the app does not show per-90 numbers.",
                    systemImage: "info.circle"
                )
                .font(.callout)
                .foregroundStyle(AppTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .cardSurface(cornerRadius: 14)
            }
        }
    }

    private func row(title: String, valueA: Double, valueB: Double) -> some View {
        HStack(spacing: 10) {
            Text(String(format: "%.2f", valueA))
                .font(.callout.weight(valueA >= valueB ? .bold : .regular))
                .monospacedDigit()
                .foregroundStyle(valueA >= valueB ? AppTheme.fmGreen : AppTheme.primaryText)
                .frame(maxWidth: .infinity, alignment: .trailing)
            Text(title)
                .font(.callout)
                .foregroundStyle(AppTheme.secondaryText)
                .frame(width: 190)
            Text(String(format: "%.2f", valueB))
                .font(.callout.weight(valueB >= valueA ? .bold : .regular))
                .monospacedDigit()
                .foregroundStyle(valueB >= valueA ? AppTheme.fmGreen : AppTheme.primaryText)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 9)
    }
}
