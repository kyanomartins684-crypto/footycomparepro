//
//  PlayerInsightsView.swift
//  FootyComparePro
//

import SwiftUI

/// Readable, deterministic analysis of a player's profile. No AI involved:
/// every sentence is derived from the player's own numbers.
struct PlayerInsightsView: View {

    let player: Player

    @Environment(AppContainer.self) private var container

    var body: some View {
        let viewModel = container.playerDetailViewModel

        VStack(alignment: .leading, spacing: 16) {
            SectionHeaderView(
                title: "Insights",
                subtitle: "Generated from this profile's attributes."
            )

            insightCard(icon: "text.alignleft", color: AppTheme.accentBlue) {
                Text(viewModel.summaryText)
                    .font(.callout)
                    .foregroundStyle(AppTheme.primaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }

            insightCard(icon: "arrow.up.circle.fill", color: AppTheme.accentGreen) {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(viewModel.topStrengths) { strength in
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(AppTheme.accentGreen)
                                .accessibilityHidden(true)
                            Text(strength.key.displayName)
                            Spacer()
                            Text("\(strength.value)")
                                .fontWeight(.bold)
                                .foregroundStyle(AppTheme.accentGreen)
                        }
                        .font(.callout)
                    }
                }
            }

            insightCard(icon: "arrow.down.circle.fill", color: AppTheme.accentOrange) {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(viewModel.developmentAreas) { area in
                        HStack {
                            Image(systemName: "exclamationmark.circle.fill")
                                .foregroundStyle(AppTheme.accentOrange)
                                .accessibilityHidden(true)
                            Text(area.key.displayName)
                            Spacer()
                            Text("\(area.value)")
                                .fontWeight(.bold)
                                .foregroundStyle(AppTheme.accentOrange)
                        }
                        .font(.callout)
                    }
                }
            }

            insightCard(icon: "figure.soccer", color: AppTheme.accentGold) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Best roles")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppTheme.secondaryText)
                    ForEach(viewModel.suggestedRoles, id: \.self) { role in
                        Label(role, systemImage: "checkmark.seal.fill")
                            .font(.callout)
                            .foregroundStyle(AppTheme.primaryText)
                    }
                }
            }
        }
        .accessibilityElement(children: .contain)
    }

    private func insightCard(
        icon: String,
        color: Color,
        @ViewBuilder content: () -> some View
    ) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
                .frame(width: 22)
                .accessibilityHidden(true)
            content()
            Spacer(minLength: 0)
        }
        .padding(12)
        .cardSurface(cornerRadius: 14)
    }
}

#Preview {
    PlayerInsightsView(player: .sample())
        .frame(width: 320)
        .padding(40)
}