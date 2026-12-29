//
//  ComparisonWinnerView.swift
//  FootyComparePro
//

import SwiftUI

/// Large result banner: winner, scores, difference and deterministic insight.
struct ComparisonWinnerView: View {

    let result: ComparisonResult

    var body: some View {
        HStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 6) {
                Label(result.winner.title, systemImage: winnerSymbol)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(winnerColor)

                Text(winnerLine)
                    .font(.callout)
                    .foregroundStyle(AppTheme.secondaryText)

                Text("Analysis: \(result.insight)")
                    .font(.callout)
                    .foregroundStyle(AppTheme.primaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: 2) {
                Text("\(result.scoreA.oneDecimalString) — \(result.scoreB.oneDecimalString)")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(AppTheme.primaryText)
                Text("Difference: \(result.scoreDifference.oneDecimalString)")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Analysis score \(result.scoreA.oneDecimalString) to \(result.scoreB.oneDecimalString)")
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(winnerColor.opacity(0.10))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(winnerColor.opacity(0.5), lineWidth: 1.4)
        )
        .accessibilityElement(children: .contain)
    }

    private var winnerColor: Color {
        switch result.winner {
        case .playerA: AppTheme.accentBlue
        case .playerB: AppTheme.accentGold
        case .even: AppTheme.accentGreen
        }
    }

    private var winnerSymbol: String {
        switch result.winner {
        case .playerA: "a.circle.fill"
        case .playerB: "b.circle.fill"
        case .even: "equal.circle.fill"
        }
    }

    private var winnerLine: String {
        switch result.winner {
        case .playerA:
            "\(result.playerA.displayName) edges out \(result.playerB.displayName)."
        case .playerB:
            "\(result.playerB.displayName) edges out \(result.playerA.displayName)."
        case .even:
            "\(result.playerA.displayName) and \(result.playerB.displayName) are level."
        }
    }
}

#Preview {
    let a = Player.sample(id: "a", firstName: "Kai", lastName: "Monteiro", overallRating: 87, pace: 94, shooting: 81)
    let b = Player.sample(id: "b", firstName: "Léo", lastName: "Santos", position: .striker, overallRating: 89, pace: 86, shooting: 92)
    ComparisonWinnerView(
        result: ComparisonService().computeComparison(playerA: a, playerB: b)
    )
    .padding(40)
    .frame(width: 760)
}