//
//  ComparisonShareCard.swift
//  FootyComparePro
//
//  A fixed-size card that can be exported as a PNG image and shared.
//

import SwiftUI

struct ComparisonShareCard: View {

    let result: ComparisonResult

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("FootyCompare Pro")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(.white)
                    Text("Head to head — fictional player data")
                        .font(.caption)
                        .foregroundStyle(.gray)
                }
                Spacer()
                Text(result.winner.title)
                    .font(.callout.weight(.bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(AppTheme.accentBlue.opacity(0.4)))
            }

            HStack(spacing: 12) {
                playerColumn(result.playerA, score: result.scoreA)
                Text("vs")
                    .font(.headline)
                    .foregroundStyle(.gray)
                playerColumn(result.playerB, score: result.scoreB)
            }

            VStack(spacing: 6) {
                ForEach(result.rows.prefix(6)) { row in
                    HStack(spacing: 8) {
                        Text("\(row.valueA)")
                            .frame(width: 34, alignment: .trailing)
                            .foregroundStyle(row.leader == .playerA ? AppTheme.accentGreen : .white)
                        Text(row.attributeName)
                            .font(.caption)
                            .foregroundStyle(.gray)
                            .frame(maxWidth: .infinity)
                            .lineLimit(1)
                        Text("\(row.valueB)")
                            .frame(width: 34, alignment: .leading)
                            .foregroundStyle(row.leader == .playerB ? AppTheme.accentGreen : .white)
                    }
                    .font(.callout.weight(.semibold))
                }
            }
            .padding(12)
            .background(RoundedRectangle(cornerRadius: 12).fill(Color.white.opacity(0.06)))

            Text("All results are computed from fictional attributes in the app database.")
                .font(.caption2)
                .foregroundStyle(.gray)
        }
        .padding(22)
        .frame(width: 420, height: 520)
        .background(Color(red: 0.06, green: 0.09, blue: 0.15))
        .environment(\.colorScheme, .dark)
    }

    private func playerColumn(_ player: Player, score: Double) -> some View {
        VStack(spacing: 4) {
            Text(player.displayName)
                .font(.headline)
                .foregroundStyle(.white)
                .lineLimit(1)
            Text("\(player.position.displayName) · \(player.club)")
                .font(.caption2)
                .foregroundStyle(.gray)
                .lineLimit(1)
            Text(score.oneDecimalString)
                .font(.title.weight(.bold))
                .foregroundStyle(AppTheme.accentGold)
        }
        .frame(maxWidth: .infinity)
    }
}
