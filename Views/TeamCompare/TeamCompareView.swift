//
//  TeamCompareView.swift
//  FootyComparePro
//
//  Team vs team screen. Built only from the bundled player database.
//

import SwiftUI

struct TeamCompareView: View {

    @Environment(AppContainer.self) private var container

    @State private var clubAID = ""
    @State private var clubBID = ""

    private var clubs: [Club] { container.playerRepository.clubs }
    private var players: [Player] { container.playerRepository.combinedPlayers() }
    private var clubA: Club? { clubs.first { $0.id == clubAID } }
    private var clubB: Club? { clubs.first { $0.id == clubBID } }

    private var result: TeamComparisonResult? {
        guard let clubA, let clubB, clubA.id != clubB.id else { return nil }
        return TeamComparisonService.compare(clubA: clubA, clubB: clubB, allPlayers: players)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header
                HonestNoteView(text: "Team vs team uses only the bundled player database. Ratings are averages of the players listed for each club. The app has no real match results, form, injuries or league table data, so it does not show them.")
                pickerRow
                if clubs.isEmpty {
                    LoadingView(title: "Loading teams…")
                        .frame(minHeight: 220)
                } else if let result {
                    winnerBanner(result)
                    radarPanel(result)
                    statPanels(result)
                    keyPlayers(result)
                } else {
                    emptyPrompt
                }
            }
            .padding(24)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Team vs Team")
                .font(.largeTitle.weight(.bold))
                .foregroundStyle(AppTheme.primaryText)
            Text("Compare two clubs with the data in the app.")
                .font(.subheadline)
                .foregroundStyle(AppTheme.secondaryText)
        }
    }

    private var pickerRow: some View {
        HStack(spacing: 12) {
            clubPicker(title: "Club A", selection: $clubAID)
            Button {
                let swap = clubAID
                clubAID = clubBID
                clubBID = swap
            } label: {
                Image(systemName: "arrow.left.arrow.right")
                    .font(.title3)
                    .frame(width: 40, height: 40)
            }
            .buttonStyle(.bordered)
            .accessibilityLabel("Swap teams")
            clubPicker(title: "Club B", selection: $clubBID)
        }
    }

    private func clubPicker(title: String, selection: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption.weight(.bold))
                .foregroundStyle(AppTheme.secondaryText)
            Picker(title, selection: selection) {
                Text("Choose a club").tag("")
                ForEach(clubs) { club in
                    Text("\(club.name) — \(club.league)").tag(club.id)
                }
            }
            .labelsHidden()
            .frame(maxWidth: 340)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface(cornerRadius: 14)
    }

    private var emptyPrompt: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Pick two different clubs", systemImage: "building.2.fill")
                .font(.headline)
                .foregroundStyle(AppTheme.primaryText)
            Text("Choose Club A and Club B above. The comparison appears as soon as both clubs are selected.")
                .font(.callout)
                .foregroundStyle(AppTheme.secondaryText)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface(cornerRadius: 14)
    }

    private func winnerBanner(_ result: TeamComparisonResult) -> some View {
        let color = winnerColor(result.winner)
        return HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text(result.winner == .even ? "Even match" : "\(result.winner == .playerA ? result.teamA.club.name : result.teamB.club.name) leads")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(color)
                Text(result.insight)
                    .font(.callout)
                    .foregroundStyle(AppTheme.primaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
            teamScore(result.teamA)
            Text("vs")
                .font(.headline)
                .foregroundStyle(AppTheme.secondaryText)
            teamScore(result.teamB)
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(color.opacity(0.12))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(color.opacity(0.55), lineWidth: 1.2)
        )
    }

    private func teamScore(_ team: TeamProfile) -> some View {
        VStack(spacing: 2) {
            Text(String(format: "%.1f", team.averageOverall))
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(AppTheme.primaryText)
            Text(team.club.name)
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppTheme.secondaryText)
                .lineLimit(1)
            Text("avg overall")
                .font(.caption2)
                .foregroundStyle(AppTheme.secondaryText)
        }
        .frame(minWidth: 130)
    }

    private func winnerColor(_ winner: ComparisonWinner) -> Color {
        switch winner {
        case .playerA: AppTheme.accentBlue
        case .playerB: AppTheme.accentGold
        case .even: AppTheme.fmGreen
        }
    }

    private func radarPanel(_ result: TeamComparisonResult) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeaderView(title: "Attribute Radar", subtitle: "Average attribute of every player at the club.")
            RadarChartView(
                axisLabels: TeamComparisonService.radarLabels,
                series: [
                    RadarSeries(id: "a", label: result.teamA.club.name, color: AppTheme.accentBlue, values: result.teamA.radarValues),
                    RadarSeries(id: "b", label: result.teamB.club.name, color: AppTheme.accentGold, values: result.teamB.radarValues)
                ],
                height: 300
            )
            .padding(14)
            .cardSurface(cornerRadius: 14)
        }
    }

    private func statPanels(_ result: TeamComparisonResult) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeaderView(title: "Team Stat Panels", subtitle: "Green marks the higher value.")
            VStack(spacing: 0) {
                HStack {
                    Text(result.teamA.club.name)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                    Text("Metric")
                        .frame(width: 190)
                    Text(result.teamB.club.name)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(AppTheme.secondaryText)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(AppTheme.panelHeaderBackground)

                ForEach(result.rows) { row in
                    HStack(spacing: 10) {
                        Text(row.text(row.valueA))
                            .font(.callout.weight(row.leader == .playerA ? .bold : .regular))
                            .monospacedDigit()
                            .foregroundStyle(row.leader == .playerA ? AppTheme.fmGreen : AppTheme.primaryText)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                        HStack(spacing: 6) {
                            Image(systemName: row.symbolName)
                                .font(.caption)
                                .foregroundStyle(AppTheme.secondaryText)
                            Text(row.name)
                                .font(.callout.weight(.medium))
                                .foregroundStyle(AppTheme.primaryText)
                                .lineLimit(1)
                        }
                        .frame(width: 190)
                        Text(row.text(row.valueB))
                            .font(.callout.weight(row.leader == .playerB ? .bold : .regular))
                            .monospacedDigit()
                            .foregroundStyle(row.leader == .playerB ? AppTheme.fmGreen : AppTheme.primaryText)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 9)
                    Divider().opacity(0.4)
                }
            }
            .cardSurface(cornerRadius: 14)
        }
    }

    private func keyPlayers(_ result: TeamComparisonResult) -> some View {
        HStack(alignment: .top, spacing: 14) {
            keyPlayersCard(result.teamA)
            keyPlayersCard(result.teamB)
        }
    }

    private func keyPlayersCard(_ team: TeamProfile) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Circle()
                    .fill(Color(hex: team.club.colorHex))
                    .frame(width: 14, height: 14)
                Text(team.club.name)
                    .font(.headline)
                    .foregroundStyle(AppTheme.primaryText)
                    .lineLimit(1)
                Spacer()
                Text("\(team.squadSize) players")
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
            }
            Text("\(team.club.city) · \(team.club.stadiumName) · founded \(team.club.foundedYear)")
                .font(.caption)
                .foregroundStyle(AppTheme.secondaryText)
                .lineLimit(1)
            Divider().opacity(0.5)
            Text("Top rated players")
                .font(.caption.weight(.bold))
                .foregroundStyle(AppTheme.secondaryText)
            if team.topPlayers.isEmpty {
                Text("No players listed for this club.")
                    .font(.callout)
                    .foregroundStyle(AppTheme.secondaryText)
            } else {
                ForEach(team.topPlayers) { player in
                    HStack(spacing: 8) {
                        PlayerAvatarView(player: player, size: 26)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(player.displayName)
                                .font(.callout.weight(.semibold))
                                .foregroundStyle(AppTheme.primaryText)
                                .lineLimit(1)
                            Text(player.position.displayName)
                                .font(.caption)
                                .foregroundStyle(AppTheme.secondaryText)
                                .lineLimit(1)
                        }
                        Spacer()
                        RatingBadgeView(rating: player.overallRating, size: .small)
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface(cornerRadius: 16)
    }
}
