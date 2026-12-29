//
//  ComparisonStatsTable.swift
//  FootyComparePro
//

import SwiftUI

/// Full attribute-by-attribute table with the leader highlighted in green.
struct ComparisonStatsTable: View {

    let result: ComparisonResult

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeaderView(
                title: "Stat by Stat",
                subtitle: "Green marks the leader in each attribute."
            )

            VStack(spacing: 0) {
                headerRow

                Divider()

                ForEach(result.rows) { row in
                    statRow(row)
                    if row.id != result.rows.last?.id {
                        Divider()
                            .opacity(0.5)
                    }
                }

                Divider()

                physicalProfileRow
            }
            .cardSurface(cornerRadius: 14)
        }
    }

    // MARK: - Header

    private var headerRow: some View {
        HStack(spacing: 10) {
            Text(result.playerA.displayName)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .trailing)
            Text("Attribute")
                .frame(width: 190)
            Text(result.playerB.displayName)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text("Δ")
                .frame(width: 52, alignment: .trailing)
        }
        .font(.caption.weight(.semibold))
        .foregroundStyle(AppTheme.secondaryText)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    // MARK: - Rows

    private func statRow(_ row: AttributeComparisonRow) -> some View {
        HStack(spacing: 10) {
            valueText(String(row.valueA), isLeading: row.leader == .playerA)
                .frame(maxWidth: .infinity, alignment: .trailing)

            HStack(spacing: 6) {
                Image(systemName: row.symbolName)
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
                    .accessibilityHidden(true)
                Text(row.attributeName)
                    .font(.callout.weight(.medium))
                    .foregroundStyle(AppTheme.primaryText)
                    .lineLimit(1)
            }
            .frame(width: 190)

            valueText(String(row.valueB), isLeading: row.leader == .playerB)
                .frame(maxWidth: .infinity, alignment: .leading)

            differenceText(row.difference)
                .frame(width: 52, alignment: .trailing)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 9)
        .background(row.leader == .tie ? Color.clear : Color.clear)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(row.attributeName): \(result.playerA.displayName) \(row.valueA), \(result.playerB.displayName) \(row.valueB)")
    }

    private func valueText(_ text: String, isLeading: Bool) -> some View {
        Text(text)
            .font(.title3.weight(.bold))
            .monospacedDigit()
            .foregroundStyle(isLeading ? AppTheme.accentGreen : AppTheme.primaryText)
    }

    private func differenceText(_ difference: Int) -> some View {
        Group {
            if difference > 0 {
                Text("+\(difference)")
                    .foregroundStyle(AppTheme.accentGreen)
            } else if difference < 0 {
                Text("\(difference)")
                    .foregroundStyle(AppTheme.accentRed)
            } else {
                Text("0")
                    .foregroundStyle(AppTheme.secondaryText)
            }
        }
        .font(.callout.weight(.semibold))
        .monospacedDigit()
    }

    // MARK: - Physical & team profile

    private var physicalProfileRow: some View {
        VStack(spacing: 0) {
            physicalLine("Age") { "\(result.playerA.age)" } bValue: { "\(result.playerB.age)" }
            physicalLine("Height") { result.playerA.formattedHeight } bValue: { result.playerB.formattedHeight }
            physicalLine("Weight") { result.playerA.formattedWeight } bValue: { result.playerB.formattedWeight }
            physicalLine("Foot") { result.playerA.preferredFoot } bValue: { result.playerB.preferredFoot }
            physicalLine("Club") { result.playerA.club } bValue: { result.playerB.club }
            physicalLine("League") { result.playerA.league } bValue: { result.playerB.league }
        }
    }

    private func physicalLine(
        _ title: String,
        aValue: () -> String,
        bValue: () -> String
    ) -> some View {
        HStack(spacing: 10) {
            Text(aValue())
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .trailing)
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppTheme.secondaryText)
                .frame(width: 190)
            Text(bValue())
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)
            Color.clear
                .frame(width: 52)
        }
        .font(.callout)
        .foregroundStyle(AppTheme.primaryText)
        .padding(.horizontal, 16)
        .padding(.vertical, 7)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(aValue()) versus \(bValue())")
    }
}

#Preview {
    let a = Player.sample(id: "a", firstName: "Kai", lastName: "Monteiro", overallRating: 87, pace: 94, shooting: 81)
    let b = Player.sample(id: "b", firstName: "Léo", lastName: "Santos", position: .striker, overallRating: 89, pace: 86, shooting: 92)
    ComparisonStatsTable(
        result: ComparisonService().computeComparison(playerA: a, playerB: b)
    )
    .padding(40)
    .frame(width: 760)
}