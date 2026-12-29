//
//  ComparisonChartView.swift
//  FootyComparePro
//

import Charts
import SwiftUI

/// One bar in the grouped comparison chart.
struct ComparisonChartPoint: Identifiable {
    let id: String
    let playerName: String
    let attributeName: String
    let value: Int
}

/// Grouped bar chart comparing every attribute between the two players.
struct ComparisonChartView: View {

    let result: ComparisonResult

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeaderView(
                title: "Attribute Comparison",
                subtitle: "Grouped bars across every measured attribute."
            )

            Chart(chartPoints) { point in
                BarMark(
                    x: .value("Attribute", point.attributeName),
                    y: .value("Rating", point.value),
                    width: .ratio(0.36)
                )
                .position(by: .value("Player", point.playerName))
                .foregroundStyle(by: .value("Player", point.playerName))
                .cornerRadius(4)
            }
            .chartForegroundStyleScale([
                result.playerA.displayName: AppTheme.accentBlue,
                result.playerB.displayName: AppTheme.accentGold
            ])
            .chartYScale(domain: 0...99)
            .chartYAxis {
                AxisMarks(position: .leading) { value in
                    AxisGridLine()
                        .foregroundStyle(AppTheme.chartGridColor)
                    AxisValueLabel()
                        .foregroundStyle(AppTheme.secondaryText)
                }
            }
            .chartXAxis {
                AxisMarks { _ in
                    AxisValueLabel()
                        .foregroundStyle(AppTheme.secondaryText)
                }
            }
            .chartLegend(position: .bottom, spacing: 16)
            .frame(height: 320)
            .padding(14)
            .cardSurface(cornerRadius: 14)
            .accessibilityLabel("Comparison chart: \(result.playerA.displayName) versus \(result.playerB.displayName)")
            .accessibilityValue(
                result.rows
                    .map { "\($0.attributeName): \($0.valueA) to \($0.valueB)" }
                    .joined(separator: ", ")
            )
        }
    }

    private var chartPoints: [ComparisonChartPoint] {
        result.rows.flatMap { row in
            [
                ComparisonChartPoint(
                    id: "A-\(row.attributeName)",
                    playerName: result.playerA.displayName,
                    attributeName: row.attributeName,
                    value: row.valueA
                ),
                ComparisonChartPoint(
                    id: "B-\(row.attributeName)",
                    playerName: result.playerB.displayName,
                    attributeName: row.attributeName,
                    value: row.valueB
                )
            ]
        }
    }
}

#Preview {
    let a = Player.sample(id: "a", firstName: "Kai", lastName: "Monteiro", overallRating: 87, pace: 94, shooting: 81)
    let b = Player.sample(id: "b", firstName: "Léo", lastName: "Santos", position: .striker, overallRating: 89, pace: 86, shooting: 92)
    ComparisonChartView(
        result: ComparisonService().computeComparison(playerA: a, playerB: b)
    )
    .padding(40)
    .frame(width: 760)
}