//
//  TutorialView.swift
//  FootyComparePro
//

import SwiftUI

/// First-run tutorial. Shows once, then stays available from About.
struct TutorialView: View {

    @Environment(AppContainer.self) private var container
    @Environment(\.dismiss) private var dismiss

    private let pages: [TutorialPage] = [
        TutorialPage(
            symbol: "house.fill",
            title: "Welcome to FootyCompare Pro",
            text: "Browse the player database on Home. Search, filter and sort players. Your last filter and sort choice is remembered for the next launch."
        ),
        TutorialPage(
            symbol: "arrow.left.arrow.right",
            title: "Compare players",
            text: "Pick two players on Compare to see every attribute side by side, with the winner of each stat marked. Add players to your watchlist to keep an eye on them."
        ),
        TutorialPage(
            symbol: "building.2.fill",
            title: "Team vs Team",
            text: "Pick two clubs on Team vs Team to compare them. The app builds the comparison from the bundled club and player data: average ratings, category ratings, top players and a radar chart. Nothing is made up."
        ),
        TutorialPage(
            symbol: "ruler",
            title: "Per-90 stats",
            text: "Per-90 means a player's goals, assists or minutes scaled to 90 minutes. Compare shows per-90 numbers only when the data set has minutes, goals and assists. When it does not, the app says so instead of showing made-up numbers."
        ),
        TutorialPage(
            symbol: "figure.soccer",
            title: "Career and Manager modes",
            text: "Create My Player starts a simulated career from age 16 to 18. Manager mode lets you run a club: pick a lineup, simulate matches and manage transfers. All match results in these modes are simulated by the app, not real data."
        ),
        TutorialPage(
            symbol: "info.circle.fill",
            title: "About the data",
            text: "Players, clubs and leagues are original fictional content. The app shows an honest note wherever real data is missing, such as match minutes, injuries or transfer values."
        )
    ]

    @State private var pageIndex = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            let page = pages[pageIndex]
            HStack(spacing: 14) {
                Image(systemName: page.symbol)
                    .font(.system(size: 30, weight: .semibold))
                    .foregroundStyle(AppTheme.accentBlue)
                    .frame(width: 56, height: 56)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(AppTheme.accentBlue.opacity(0.15))
                    )
                Text(page.title)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(AppTheme.primaryText)
                    .lineLimit(2)
                Spacer()
            }

            Text(page.text)
                .font(.callout)
                .foregroundStyle(AppTheme.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)

            Spacer(minLength: 0)

            HStack(spacing: 8) {
                ForEach(pages.indices, id: \.self) { index in
                    Circle()
                        .fill(index == pageIndex ? AppTheme.accentBlue : AppTheme.separatorColor)
                        .frame(width: 8, height: 8)
                }
                Spacer()
                Button("Skip") {
                    finish()
                }
                if pageIndex > 0 {
                    Button("Back") {
                        pageIndex -= 1
                    }
                }
                Button(pageIndex == pages.count - 1 ? "Start" : "Next") {
                    if pageIndex == pages.count - 1 {
                        finish()
                    } else {
                        pageIndex += 1
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.accentBlue)
            }
        }
        .padding(26)
        .platformTutorialFrame()
        .background(AppTheme.appBackground)
    }

    private func finish() {
        container.settingsService.tutorialSeen = true
        container.appState.isShowingTutorial = false
        dismiss()
    }
}

private extension View {
    @ViewBuilder
    func platformTutorialFrame() -> some View {
        #if os(macOS)
        self.frame(width: 520, height: 400)
        #else
        self.frame(maxWidth: .infinity, maxHeight: .infinity)
        #endif
    }
}

private struct TutorialPage {
    let symbol: String
    let title: String
    let text: String
}
