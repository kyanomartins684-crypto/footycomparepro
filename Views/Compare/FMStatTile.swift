//
//  FMStatTile.swift
//  FootyComparePro
//
//  Football Manager style stat tile used on compare screens.
//

import SwiftUI

struct FMStatTile: View {

    let title: String
    let textA: String
    let textB: String
    let valueA: Double
    let valueB: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title.uppercased())
                .font(.caption2.weight(.bold))
                .tracking(0.6)
                .foregroundStyle(AppTheme.secondaryText)
                .lineLimit(1)
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(textA)
                    .font(.title3.weight(.bold))
                    .monospacedDigit()
                    .foregroundStyle(valueA >= valueB ? AppTheme.fmGreen : AppTheme.primaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text("vs")
                    .font(.caption2)
                    .foregroundStyle(AppTheme.secondaryText)
                Text(textB)
                    .font(.title3.weight(.bold))
                    .monospacedDigit()
                    .foregroundStyle(valueB >= valueA ? AppTheme.fmGreen : AppTheme.primaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(AppTheme.statTileBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(AppTheme.cardBorderColor, lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(textA) against \(textB)")
    }
}
