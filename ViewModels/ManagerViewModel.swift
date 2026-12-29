//
//  ManagerViewModel.swift
//  FootyComparePro
//
//  Manager mode: pick a club, set the lineup, simulate matches round by
//  round, follow the league table, make transfers and move season by season.
//  Every score and table entry is simulated by the app.
//

import Foundation
import Observation

@MainActor
@Observable
final class ManagerViewModel {

    private let container: AppContainer

    private(set) var save: ManagerSave?

    init(container: AppContainer) {
        self.container = container
        container.playerRepository.loadIfNeeded()
        self.save = GameSaveStore.load(ManagerSave.self, name: "manager")
    }

    // MARK: - Lookups

    var clubs: [Club] { container.playerRepository.clubs }

    var leagues: [League] { container.playerRepository.leagues }

    func leagueClubs(_ leagueName: String) -> [Club] {
        clubs.filter { $0.league == leagueName }
    }

    func players(clubName: String) -> [Player] {
        container.playerRepository.combinedPlayers().filter { $0.club == clubName }
    }

    var squadPlayers: [Player] {
        guard let save else { return [] }
        let all = container.playerRepository.combinedPlayers()
        return save.squadIDs.compactMap { id in all.first { $0.id == id } }
    }

    var formation: Formation {
        Formation(rawValue: save?.formationRaw ?? "") ?? .f433
    }

    var schedule: [[(home: String, away: String)]] {
        guard let save else { return [] }
        let names = leagueClubs(save.leagueName).map(\.name)
        return ManagerViewModel.roundRobin(names)
    }

    var seasonComplete: Bool {
        guard let save else { return false }
        return save.roundIndex >= schedule.count
    }

    var tableSorted: [ManagerTableRow] {
        guard let save else { return [] }
        return save.table.sorted { a, b in
            if a.points != b.points { return a.points > b.points }
            if a.goalDifference != b.goalDifference { return a.goalDifference > b.goalDifference }
            return a.goalsFor > b.goalsFor
        }
    }

    var nextFixture: String? {
        guard let save, !seasonComplete else { return nil }
        let fixtures = schedule[save.roundIndex]
        for fixture in fixtures {
            if fixture.home == save.clubName { return "vs \(fixture.away) (home)" }
            if fixture.away == save.clubName { return "vs \(fixture.home) (away)" }
        }
        return nil
    }

    // MARK: - Start

    func startCareer(club: Club, budget: Double = 25_000_000) {
        let squad = players(clubName: club.name)
        let rows = leagueClubs(club.league).map { ManagerTableRow(clubName: $0.name) }
        save = ManagerSave(
            clubName: club.name,
            leagueName: club.league,
            seasonNumber: 1,
            roundIndex: 0,
            budget: budget,
            formationRaw: Formation.f433.rawValue,
            lineup: [:],
            table: rows,
            results: [],
            squadIDs: squad.map(\.id),
            trophies: []
        )
        autoPickLineup()
        persist()
    }

    // MARK: - Lineup

    func setFormation(_ formation: Formation) {
        guard var save else { return }
        let old = Formation(rawValue: save.formationRaw) ?? .f433
        // Keep players that still fit a slot by position title.
        let byTitle = Dictionary(uniqueKeysWithValues: old.slots.map { ($0.title, save.lineup[$0.id]) })
        save.formationRaw = formation.rawValue
        save.lineup = [:]
        for slot in formation.slots {
            if let playerID = byTitle[slot.title] ?? nil {
                save.lineup[slot.id] = playerID
            }
        }
        self.save = save
        autoPickLineup()
        persist()
    }

    func setPlayer(_ playerID: String?, for slotID: String) {
        guard var save else { return }
        if let playerID {
            save.lineup[slotID] = playerID
        } else {
            save.lineup.removeValue(forKey: slotID)
        }
        self.save = save
        persist()
    }

    /// Fills empty slots with the best available squad players by position.
    func autoPickLineup() {
        guard var save else { return }
        let players = squadPlayers
        var used = Set(save.lineup.values)
        save.lineup = save.lineup.filter { slotID, playerID in
            formation.slots.contains { $0.id == slotID } && players.contains { $0.id == playerID }
        }
        used = Set(save.lineup.values)
        for slot in formation.slots where save.lineup[slot.id] == nil {
            let available = players.filter { !used.contains($0.id) }
            guard let best = available.max(by: { score($0, for: slot) < score($1, for: slot) }) else { continue }
            save.lineup[slot.id] = best.id
            used.insert(best.id)
        }
        self.save = save
        persist()
    }

    private func score(_ player: Player, for slot: SquadSlot) -> Int {
        let fit = slot.acceptedPositions.contains(player.position) ? 20 : 0
        return player.overallRating + fit
    }

    // MARK: - Match simulation

    func playNextRound() {
        guard var save, !seasonComplete else { return }
        let fixtures = schedule[save.roundIndex]
        for fixture in fixtures {
            let homeStrength = teamStrength(fixture.home)
            let awayStrength = teamStrength(fixture.away)
            let (homeGoals, awayGoals) = simulateScore(homeStrength: homeStrength, awayStrength: awayStrength)
            save.results.append(
                ManagerMatchResult(
                    season: save.seasonNumber,
                    round: save.roundIndex + 1,
                    home: fixture.home,
                    away: fixture.away,
                    homeGoals: homeGoals,
                    awayGoals: awayGoals
                )
            )
            applyResult(home: fixture.home, away: fixture.away, homeGoals: homeGoals, awayGoals: awayGoals, to: &save.table)
        }
        if save.results.count > 200 {
            save.results.removeFirst(save.results.count - 200)
        }
        save.roundIndex += 1
        self.save = save
        persist()
    }

    func playToSeasonEnd() {
        var guardCount = 0
        while !seasonComplete && guardCount < 40 {
            playNextRound()
            guardCount += 1
        }
    }

    private func teamStrength(_ clubName: String) -> Double {
        if let save, clubName == save.clubName {
            let starters = save.lineup.values.compactMap { id in
                squadPlayers.first { $0.id == id }
            }
            if starters.count >= 7 {
                return Double(starters.reduce(0) { $0 + $1.overallRating }) / Double(starters.count)
            }
        }
        let list = players(clubName: clubName)
        guard !list.isEmpty else { return 70 }
        return Double(list.reduce(0) { $0 + $1.overallRating }) / Double(list.count)
    }

    private func simulateScore(homeStrength: Double, awayStrength: Double) -> (Int, Int) {
        let homeExpected = max(0.2, 1.35 + (homeStrength - awayStrength) / 22.0 + 0.15)
        let awayExpected = max(0.2, 1.10 - (homeStrength - awayStrength) / 22.0)
        return (poisson(homeExpected), poisson(awayExpected))
    }

    /// Small Poisson sampler for simulated goals.
    private func poisson(_ mean: Double) -> Int {
        let limit = exp(-mean)
        var product = 1.0
        var count = 0
        repeat {
            count += 1
            product *= Double.random(in: 0...1)
        } while product > limit && count < 12
        return max(0, count - 1)
    }

    private func applyResult(home: String, away: String, homeGoals: Int, awayGoals: Int, to table: inout [ManagerTableRow]) {
        func update(_ club: String, scored: Int, conceded: Int) {
            guard let index = table.firstIndex(where: { $0.clubName == club }) else { return }
            table[index].played += 1
            table[index].goalsFor += scored
            table[index].goalsAgainst += conceded
            if scored > conceded {
                table[index].won += 1
                table[index].points += 3
            } else if scored == conceded {
                table[index].drawn += 1
                table[index].points += 1
            } else {
                table[index].lost += 1
            }
        }
        update(home, scored: homeGoals, conceded: awayGoals)
        update(away, scored: awayGoals, conceded: homeGoals)
    }

    // MARK: - Season end

    var finalPosition: Int? {
        guard let save, seasonComplete else { return nil }
        return tableSorted.firstIndex { $0.clubName == save.clubName }.map { $0 + 1 }
    }

    var isRetired: Bool { save?.isRetired == true }

    var seasonHistory: [ManagerSeasonRecord] { save?.seasonHistory ?? [] }

    var totalSeasonsManaged: Int { seasonHistory.count }

    var bestFinish: Int? { seasonHistory.map(\.position).min() }

    var totalWins: Int { seasonHistory.reduce(0) { $0 + $1.won } }

    var totalPoints: Int { seasonHistory.reduce(0) { $0 + $1.points } }

    func startNextSeason() {
        guard var save, seasonComplete, save.isRetired != true else { return }
        let position = tableSorted.firstIndex { $0.clubName == save.clubName }.map { $0 + 1 } ?? 10
        let prize = Double(max(1, 21 - position)) * 1_500_000
        save.budget += prize

        // Record the finished season for the career summary.
        let row = tableSorted.first { $0.clubName == save.clubName }
        var trophyLabel: String?
        if position == 1 {
            trophyLabel = "League Champion \(save.leagueName) — Season \(save.seasonNumber) (simulated)"
        } else if position <= 3 {
            trophyLabel = "Top 3 Finish — Season \(save.seasonNumber) (simulated)"
        }
        let record = ManagerSeasonRecord(
            seasonNumber: save.seasonNumber,
            clubName: save.clubName,
            leagueName: save.leagueName,
            position: position,
            points: row?.points ?? 0,
            won: row?.won ?? 0,
            drawn: row?.drawn ?? 0,
            lost: row?.lost ?? 0,
            trophyLabel: trophyLabel
        )
        var history = save.seasonHistory ?? []
        history.append(record)
        save.seasonHistory = history
        if let trophyLabel {
            save.trophies.append(trophyLabel)
        }

        save.seasonNumber += 1
        save.roundIndex = 0
        save.table = leagueClubs(save.leagueName).map { ManagerTableRow(clubName: $0.name) }
        save.results = []
        self.save = save
        persist()
    }

    /// Ends the manager career and keeps the season history for the summary.
    func endCareer() {
        guard var save else { return }
        // If the current season is finished but not yet rolled over, record it.
        if seasonComplete, (save.seasonHistory ?? []).last?.seasonNumber != save.seasonNumber {
            let position = tableSorted.firstIndex { $0.clubName == save.clubName }.map { $0 + 1 } ?? 0
            let row = tableSorted.first { $0.clubName == save.clubName }
            var history = save.seasonHistory ?? []
            history.append(
                ManagerSeasonRecord(
                    seasonNumber: save.seasonNumber,
                    clubName: save.clubName,
                    leagueName: save.leagueName,
                    position: position,
                    points: row?.points ?? 0,
                    won: row?.won ?? 0,
                    drawn: row?.drawn ?? 0,
                    lost: row?.lost ?? 0,
                    trophyLabel: nil
                )
            )
            save.seasonHistory = history
        }
        save.isRetired = true
        self.save = save
        persist()
    }

    // MARK: - Transfers

    func estimatedPrice(for player: Player) -> Double {
        let value = Double(player.overallRating * player.overallRating) * 900
        return (value / 100_000).rounded() * 100_000
    }

    var transferTargets: [Player] {
        guard let save else { return [] }
        let squad = Set(save.squadIDs)
        return container.playerRepository.combinedPlayers()
            .filter { !squad.contains($0.id) }
            .sorted { $0.overallRating > $1.overallRating }
    }

    func canAfford(_ player: Player) -> Bool {
        guard let save else { return false }
        return save.budget >= estimatedPrice(for: player) && save.squadIDs.count < 25
    }

    @discardableResult
    func sign(_ player: Player) -> String {
        guard var save else { return "No active save." }
        let price = estimatedPrice(for: player)
        guard save.budget >= price else { return "Not enough budget for \(player.displayName)." }
        guard save.squadIDs.count < 25, !save.squadIDs.contains(player.id) else { return "Squad is full or player already signed." }
        save.budget -= price
        save.squadIDs.append(player.id)
        self.save = save
        persist()
        return "Signed \(player.displayName) for £\(budgetLabel(price))."
    }

    @discardableResult
    func sell(_ player: Player) -> String {
        guard var save, save.squadIDs.contains(player.id) else { return "Player is not in your squad." }
        guard save.squadIDs.count > 11 else { return "You need at least 11 players." }
        let fee = estimatedPrice(for: player) / 2
        save.budget += fee
        save.squadIDs.removeAll { $0 == player.id }
        save.lineup = save.lineup.filter { $0.value != player.id }
        self.save = save
        persist()
        return "Sold \(player.displayName) for £\(budgetLabel(fee))."
    }

    func budgetLabel(_ value: Double) -> String {
        if value >= 1_000_000 {
            return String(format: "£%.1fM", value / 1_000_000)
        }
        return String(format: "£%.0fk", value / 1_000)
    }

    var unrestictedBudgetLabel: String {
        budgetLabel(save?.budget ?? 0)
    }

    func deleteSave() {
        save = nil
        GameSaveStore.delete(name: "manager")
    }

    private func persist() {
        guard let save else { return }
        GameSaveStore.save(save, name: "manager")
    }

    // MARK: - Round-robin schedule

    /// Single round-robin (every club plays every other club once).
    static func roundRobin(_ clubs: [String]) -> [[(home: String, away: String)]] {
        var list = clubs
        if list.count % 2 == 1 {
            list.append("BYE")
        }
        let n = list.count
        guard n >= 2 else { return [] }
        var rounds: [[(home: String, away: String)]] = []
        for round in 0..<(n - 1) {
            var fixtures: [(home: String, away: String)] = []
            for i in 0..<(n / 2) {
                let home = list[i]
                let away = list[n - 1 - i]
                if home != "BYE" && away != "BYE" {
                    fixtures.append((home, away))
                }
            }
            rounds.append(fixtures)
            // Rotate all but the first club.
            let last = list.removeLast()
            list.insert(last, at: 1)
            _ = round
        }
        return rounds
    }
}
