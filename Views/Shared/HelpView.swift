//
//  HelpView.swift
//  FootyComparePro
//

import SwiftUI

/// Help content for a specific topic, presented as a sheet.
struct HelpView: View {

    enum Topic: String, Identifiable, CaseIterable {
        case compare
        case squad
        case customPlayers
        case subscriptions

        var id: String { rawValue }

        var title: String {
            switch self {
            case .compare: "How to Compare Players"
            case .squad: "How to Build a Squad"
            case .customPlayers: "How to Create Custom Players"
            case .subscriptions: "How Subscriptions Work"
            }
        }
    }

    let topic: Topic

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(topic.title)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(AppTheme.primaryText)
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(AppTheme.secondaryText)
                }
                .buttonStyle(.plain)
                .platformHelp("Close")
                .accessibilityLabel("Close help")
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                        HStack(alignment: .top, spacing: 10) {
                            Text("\(index + 1)")
                                .font(.callout.weight(.bold))
                                .foregroundStyle(AppTheme.accentBlue)
                                .frame(width: 22, height: 22)
                                .background(Circle().fill(AppTheme.accentBlue.opacity(0.15)))
                                .accessibilityHidden(true)
                            Text(step)
                                .font(.callout)
                                .foregroundStyle(AppTheme.primaryText)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
        }
        .padding(24)
        .frame(width: 520, height: 460)
        .background(AppTheme.appBackground)
    }

    private var steps: [String] {
        switch topic {
        case .compare:
            [
                "Open the Compare section from the sidebar.",
                "Click Choose Player in either slot, or drag a player card from the database or Favorites onto a slot.",
                "As soon as both slots are filled, the comparison runs automatically and shows every attribute side by side.",
                "Free accounts get 5 completed comparisons per day. Pro accounts get unlimited comparisons plus CSV and text exports.",
                "Press Save to keep a comparison, or Export CSV / Export Report to save it to disk."
            ]
        case .squad:
            [
                "Open Squad Builder from the sidebar.",
                "Pick a formation (4-3-3, 4-2-3-1, 4-4-2, 3-5-2 or 4-3-1-2).",
                "Click any slot to choose a player, or drag a player card from Favorites onto the pitch.",
                "Players placed outside their natural position get a warning — you can still play them there.",
                "Watch the Squad Analysis panel for average overall, attack/midfield/defense scores and chemistry.",
                "Name your squad and press Save. Free accounts can keep one squad; Pro accounts get unlimited."
            ]
        case .customPlayers:
            [
                "Custom players are a Pro feature — unlock them from the paywall.",
                "Open Custom Players from the sidebar and press Create Player.",
                "Fill in identity details, then use the sliders to shape every attribute from 1 to 99.",
                "Add strengths, weaknesses and play style tags as comma-separated lists.",
                "Press Save Player. Your creation joins the main database: searchable, filterable, comparable and favorite-able."
            ]
        case .subscriptions:
            [
                "FootyCompare Pro is free to use with daily limits: 5 comparisons per day, 3 saved comparisons and 1 squad.",
                "Pro removes every limit and unlocks the custom player editor, advanced insights and all exports.",
                "Choose Monthly or Yearly in the paywall. The yearly plan is the best value.",
                "Payments are handled entirely by Apple. You never share payment details with the app.",
                "Purchases sync to your Apple ID and can be restored at any time from Subscription settings."
            ]
        }
    }
}