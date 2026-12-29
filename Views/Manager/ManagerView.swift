//
//  ManagerView.swift
//  FootyComparePro
//
//  Manager mode: pick a club, set the lineup, simulate matches, follow the
//  table, sign players and move season by season. All results are simulated.
//

import SwiftUI

struct ManagerView: View {

    @Environment(AppContainer.self) private var container

    var body: some View {
        ScrollView {
            let viewModel = container.managerViewModel
            VStack(alignment: .leading, spacing: 18) {
                header

                HonestNoteView(text: "Manager mode is a game. League scores, tables, trophies and transfer fees are simulated or estimated by the app. They are not real match results or real transfer values.")

                if let save = viewModel.save {
                    if save.isRetired == true {
                        ManagerSummaryView(save: save)
                    } else {
                        ManagerDashboardView(save: save)
                    }
                } else {
                    ManagerClubPickerView()
                }
            }
            .padding(24)
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Manager")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(AppTheme.primaryText)
                Text("Pick a club, set your XI, simulate the season.")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.secondaryText)
            }
            Spacer()
        }
    }
}

// MARK: - Club picker

private struct ManagerClubPickerView: View {

    @Environment(AppContainer.self) private var container

    @State private var leagueName = ""

    var body: some View {
        let viewModel = container.managerViewModel
        let leagues = viewModel.leagues
        let selectedLeague = leagueName.isEmpty ? leagues.first?.name ?? "" : leagueName
        let clubs = viewModel.leagueClubs(selectedLeague)

        VStack(alignment: .leading, spacing: 14) {
            CardPanel(title: "Choose a Club") {
                if leagues.isEmpty {
                    LoadingView(title: "Loading clubs…")
                        .frame(height: 180)
                } else {
                    Picker("League", selection: Binding(
                        get: { selectedLeague },
                        set: { leagueName = $0 }
                    )) {
                        ForEach(leagues) { league in
                            Text(league.name).tag(league.name)
                        }
                    }
                    .frame(maxWidth: 360)

                    LazyVGrid(
                        columns: [GridItem(.adaptive(minimum: 240, maximum: 320), spacing: 12)],
                        spacing: 12
                    ) {
                        ForEach(clubs) { club in
                            Button {
                                viewModel.startCareer(club: club)
                            } label: {
                                HStack(spacing: 10) {
                                    Circle()
                                        .fill(Color(hex: club.colorHex))
                                        .frame(width: 30, height: 30)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(club.name)
                                            .font(.callout.weight(.semibold))
                                            .foregroundStyle(AppTheme.primaryText)
                                            .lineLimit(1)
                                        Text("\(club.city) · \(viewModel.players(clubName: club.name).count) players")
                                            .font(.caption)
                                            .foregroundStyle(AppTheme.secondaryText)
                                            .lineLimit(1)
                                    }
                                    Spacer(minLength: 0)
                                }
                                .padding(12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .fill(AppTheme.cardBackground)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Dashboard

private struct ManagerDashboardView: View {

    @Environment(AppContainer.self) private var container

    let save: ManagerSave

    @State private var message: String?
    @State private var transferFilter: PlayerPosition?

    var body: some View {
        let viewModel = container.managerViewModel
        let players = viewModel.squadPlayers

        VStack(alignment: .leading, spacing: 18) {
            // Club overview
            HStack(spacing: 14) {
                SummaryStatCard(title: "Season", value: save.seasonNumber, icon: "calendar", color: AppTheme.accentBlue)
                SummaryStatCard(title: "League Position", value: viewModel.finalPosition ?? currentPosition(viewModel), icon: "list.number", color: AppTheme.accentGold)
                VStack(alignment: .leading, spacing: 2) {
                    Text(viewModel.unrestictedBudgetLabel)
                        .font(.title2.weight(.bold))
                        .foregroundStyle(AppTheme.primaryText)
                    Text("Transfer Budget (estimated)")
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryText)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .cardSurface(cornerRadius: 14)
                SummaryStatCard(title: "Squad Size", value: players.count, icon: "person.3.fill", color: AppTheme.accentGreen)
            }

            CardPanel(title: "\(save.clubName) — \(save.leagueName)") {
                HStack(spacing: 10) {
                    Button {
                        viewModel.playNextRound()
                    } label: {
                        Label("Play Next Match", systemImage: "play.fill")
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(AppTheme.accentGreen)
                    .disabled(viewModel.seasonComplete)

                    Button {
                        viewModel.playToSeasonEnd()
                    } label: {
                        Label("Simulate to Season End", systemImage: "forward.end.fill")
                    }
                    .buttonStyle(.bordered)
                    .disabled(viewModel.seasonComplete)

                    Spacer()

                    if viewModel.seasonComplete {
                        Button {
                            viewModel.startNextSeason()
                        } label: {
                            Label("Start Next Season", systemImage: "arrow.right.circle.fill")
                        }
                        .buttonStyle(.borderedProminent)
                    } else if let fixture = viewModel.nextFixture {
                        Text("Next: \(fixture)")
                            .font(.callout)
                            .foregroundStyle(AppTheme.secondaryText)
                            .lineLimit(1)
                    }

                    Button(role: .destructive) {
                        viewModel.endCareer()
                    } label: {
                        Label("End Career", systemImage: "flag.checkered")
                    }
                    .buttonStyle(.bordered)

                    Button(role: .destructive) {
                        viewModel.deleteSave()
                    } label: {
                        Label("New Career", systemImage: "arrow.counterclockwise")
                    }
                    .buttonStyle(.bordered)
                }
            }

            if !viewModel.seasonHistory.isEmpty {
                ManagerSeasonHistoryView(records: viewModel.seasonHistory)
            }

            HStack(alignment: .top, spacing: 16) {
                // Lineup
                CardPanel(title: "Starting XI — \(viewModel.formation.rawValue)") {
                    FormationPickerView(selection: Binding(
                        get: { viewModel.formation },
                        set: { viewModel.setFormation($0) }
                    ))

                    if players.count < 11 {
                        Text("Not enough players in the squad to fill 11 slots.")
                            .font(.caption)
                            .foregroundStyle(AppTheme.accentOrange)
                    }

                    VStack(spacing: 6) {
                        ForEach(viewModel.formation.slots) { slot in
                            HStack(spacing: 8) {
                                Text(slot.title)
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(AppTheme.secondaryText)
                                    .frame(width: 40, alignment: .leading)
                                Picker("Position \(slot.id)", selection: Binding(
                                    get: { save.lineup[slot.id] ?? "" },
                                    set: { viewModel.setPlayer($0.isEmpty ? nil : $0, for: slot.id) }
                                )) {
                                    Text("Empty").tag("")
                                    ForEach(players) { player in
                                        Text("\(player.displayName) · \(player.overallRating) (\(player.positionAbbreviation))")
                                            .tag(player.id)
                                    }
                                }
                                .labelsHidden()
                                .frame(maxWidth: 280)
                            }
                        }
                    }

                    Button("Auto-Pick Best XI") {
                        viewModel.autoPickLineup()
                    }
                    .buttonStyle(.bordered)
                }

                // League table
                CardPanel(title: "League Table (simulated)") {
                    VStack(spacing: 4) {
                        HStack {
                            Text("#").frame(width: 22, alignment: .leading)
                            Text("Club").frame(maxWidth: .infinity, alignment: .leading)
                            Text("P").frame(width: 26)
                            Text("W").frame(width: 26)
                            Text("D").frame(width: 26)
                            Text("L").frame(width: 26)
                            Text("GD").frame(width: 32)
                            Text("Pts").frame(width: 34)
                        }
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AppTheme.secondaryText)

                        ForEach(Array(viewModel.tableSorted.enumerated()), id: \.element.id) { index, row in
                            HStack {
                                Text("\(index + 1)").frame(width: 22, alignment: .leading)
                                Text(row.clubName)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .lineLimit(1)
                                    .foregroundStyle(row.clubName == save.clubName ? AppTheme.accentBlue : AppTheme.primaryText)
                                    .fontWeight(row.clubName == save.clubName ? .bold : .regular)
                                Text("\(row.played)").frame(width: 26)
                                Text("\(row.won)").frame(width: 26)
                                Text("\(row.drawn)").frame(width: 26)
                                Text("\(row.lost)").frame(width: 26)
                                Text("\(row.goalDifference)").frame(width: 32)
                                Text("\(row.points)").frame(width: 34).bold()
                            }
                            .font(.caption)
                            .foregroundStyle(AppTheme.primaryText)
                            .padding(.vertical, 2)
                        }
                    }
                }
            }

            // Squad
            CardPanel(title: "Squad (\(players.count))") {
                VStack(spacing: 4) {
                    ForEach(players.sorted { $0.overallRating > $1.overallRating }) { player in
                        HStack(spacing: 8) {
                            PlayerAvatarView(player: player, size: 22)
                            Text(player.displayName)
                                .font(.callout)
                                .foregroundStyle(AppTheme.primaryText)
                                .lineLimit(1)
                            Text(player.positionAbbreviation)
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(AppTheme.secondaryText)
                            Spacer()
                            Text("\(player.overallRating)")
                                .font(.callout.weight(.bold))
                                .foregroundStyle(AppTheme.attributeColor(player.overallRating))
                            Text(viewModel.budgetLabel(viewModel.estimatedPrice(for: player) / 2))
                                .font(.caption)
                                .foregroundStyle(AppTheme.secondaryText)
                                .frame(width: 66, alignment: .trailing)
                            Button("Sell") {
                                message = viewModel.sell(player)
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                        }
                    }
                }
            }

            // Transfers
            CardPanel(title: "Transfer Market (estimated values)") {
                HStack {
                    Picker("Position", selection: $transferFilter) {
                        Text("All positions").tag(PlayerPosition?.none)
                        ForEach(PlayerPosition.allCases) { pos in
                            Text(pos.displayName).tag(PlayerPosition?.some(pos))
                        }
                    }
                    .frame(width: 220)
                    Spacer()
                    if let message {
                        Text(message)
                            .font(.caption)
                            .foregroundStyle(AppTheme.accentGreen)
                            .lineLimit(1)
                    }
                }

                let targets = viewModel.transferTargets
                    .filter { transferFilter == nil || $0.position == transferFilter }
                    .prefix(25)

                VStack(spacing: 4) {
                    ForEach(Array(targets)) { player in
                        HStack(spacing: 8) {
                            Text(player.displayName)
                                .font(.callout)
                                .foregroundStyle(AppTheme.primaryText)
                                .lineLimit(1)
                            Text("\(player.positionAbbreviation) · \(player.club)")
                                .font(.caption)
                                .foregroundStyle(AppTheme.secondaryText)
                                .lineLimit(1)
                            Spacer()
                            Text("\(player.overallRating)")
                                .font(.callout.weight(.bold))
                                .foregroundStyle(AppTheme.attributeColor(player.overallRating))
                            Text(viewModel.budgetLabel(viewModel.estimatedPrice(for: player)))
                                .font(.caption)
                                .foregroundStyle(AppTheme.secondaryText)
                                .frame(width: 66, alignment: .trailing)
                            Button("Sign") {
                                message = viewModel.sign(player)
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.small)
                            .disabled(!viewModel.canAfford(player))
                        }
                    }
                }
            }

            if !save.trophies.isEmpty {
                CardPanel(title: "Honours (simulated)") {
                    ForEach(save.trophies, id: \.self) { trophy in
                        Label(trophy, systemImage: "trophy.fill")
                            .font(.caption)
                            .foregroundStyle(AppTheme.accentGold)
                    }
                }
            }
        }
    }

    private func currentPosition(_ viewModel: ManagerViewModel) -> Int {
        (viewModel.tableSorted.firstIndex { $0.clubName == save.clubName } ?? 0) + 1
    }
}

// MARK: - Season history

private struct ManagerSeasonHistoryView: View {
    let records: [ManagerSeasonRecord]

    var body: some View {
        CardPanel(title: "Season History (simulated)") {
            VStack(spacing: 6) {
                ForEach(records) { record in
                    HStack(spacing: 8) {
                        Text("S\(record.seasonNumber) · \(record.clubName)")
                            .font(.callout)
                            .foregroundStyle(AppTheme.primaryText)
                            .lineLimit(1)
                        Spacer()
                        Text("\(record.won)W \(record.drawn)D \(record.lost)L · \(record.points) pts")
                            .font(.caption)
                            .foregroundStyle(AppTheme.secondaryText)
                            .lineLimit(1)
                        Text("P\(record.position)")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(record.position == 1 ? AppTheme.accentGold : AppTheme.primaryText)
                    }
                    .padding(.vertical, 2)
                }
            }
        }
    }
}

// MARK: - Career summary

private struct ManagerSummaryView: View {

    @Environment(AppContainer.self) private var container

    let save: ManagerSave

    var body: some View {
        let viewModel = container.managerViewModel
        VStack(alignment: .leading, spacing: 16) {
            CardPanel(title: "Manager Career Summary — \(save.clubName)") {
                Text("Seasons managed: \(viewModel.totalSeasonsManaged) · Best finish: \(viewModel.bestFinish.map { "#\($0)" } ?? "—") · Total wins: \(viewModel.totalWins) · Total points: \(viewModel.totalPoints)")
                    .font(.callout)
                    .foregroundStyle(AppTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
                if !save.trophies.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Honours (simulated)")
                            .font(.callout.weight(.semibold))
                            .foregroundStyle(AppTheme.primaryText)
                        ForEach(save.trophies, id: \.self) { trophy in
                            Label(trophy, systemImage: "trophy.fill")
                                .font(.caption)
                                .foregroundStyle(AppTheme.accentGold)
                        }
                    }
                }
                Button(role: .destructive) {
                    viewModel.deleteSave()
                } label: {
                    Label("Start New Career", systemImage: "arrow.counterclockwise")
                }
                .buttonStyle(.bordered)
            }

            if !viewModel.seasonHistory.isEmpty {
                ManagerSeasonHistoryView(records: viewModel.seasonHistory)
            }
        }
    }
}
