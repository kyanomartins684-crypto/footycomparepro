//
//  TeamComparisonService.swift
//  FootyComparePro
//
//  Team vs team comparison. Every number is an average or a count taken
//  directly from the bundled player database. No match results are invented.
//

import Foundation

/// Snapshot of one club, calculated from the players listed for it.
struct TeamProfile: Hashable, Sendable {
    let club: Club
    let squad: [Player]
    let squadSize: Int
    let averageOverall: Double
    let averagePotential: Double
    let averageAge: Double
    let attackRating: Double
    let midfieldRating: Double
    let defenceRating: Double
    let goalkeepingRating: Double
    let pace: Double
    let shooting: Double
    let passing: Double
    let dribbling: Double
    let defending: Double
    let physical: Double
    let topPlayers: [Player]

    /// Attribute averages in display order, for the radar chart.
    var radarValues: [Double] {
        [pace, shooting, passing, dribbling, defending, physical].map { $0 / 99.0 }
    }
}

struct TeamComparisonRow: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let symbolName: String
    let valueA: Double
    let valueB: Double
    let isWholeNumber: Bool

    var leader: ComparisonLeader {
        if abs(valueA - valueB) < 0.05 { return .tie }
        return valueA > valueB ? .playerA : .playerB
    }

    func text(_ value: Double) -> String {
        if isWholeNumber {
            return Int(value.rounded()).description
        }
        return String(format: "%.1f", value)
    }
}

struct TeamComparisonResult: Hashable, Sendable {
    let teamA: TeamProfile
    let teamB: TeamProfile
    let rows: [TeamComparisonRow]
    let winner: ComparisonWinner
    let insight: String
}

enum TeamComparisonService {

    static let radarLabels = ["Pace", "Shooting", "Passing", "Dribbling", "Defending", "Physical"]

    static func profile(for club: Club, players: [Player]) -> TeamProfile {
        let squad = players.filter { $0.club == club.name }
        let count = max(squad.count, 1)
        func average(_ keyPath: KeyPath<Player, Int>) -> Double {
            guard !squad.isEmpty else { return 0 }
            return Double(squad.reduce(0) { $0 + $1[keyPath: keyPath] }) / Double(count)
        }
        func categoryAverage(_ category: PositionCategory, includeGoalkeeping: Bool = false) -> Double {
            let group = squad.filter { $0.position.category == category }
            guard !group.isEmpty else { return 0 }
            if includeGoalkeeping {
                return group.reduce(0.0) { $0 + Double($1.overallRating) } / Double(group.count)
            }
            return group.reduce(0.0) { $0 + $1.averageOutfieldAttribute } / Double(group.count)
        }

        let defenders = squad.filter { $0.position.category == .defender }
        let keepers = squad.filter { $0.position == .goalkeeper }
        let defenceRating = defenders.isEmpty
            ? categoryAverage(.defender)
            : defenders.reduce(0.0) { $0 + $1.averageOutfieldAttribute } / Double(defenders.count)
        let goalkeepingRating = keepers.isEmpty
            ? 0
            : keepers.reduce(0.0) { $0 + Double($1.goalkeeping) } / Double(keepers.count)

        return TeamProfile(
            club: club,
            squad: squad,
            squadSize: squad.count,
            averageOverall: average(\.overallRating),
            averagePotential: average(\.potentialRating),
            averageAge: squad.isEmpty ? 0 : Double(squad.reduce(0) { $0 + $1.age }) / Double(squad.count),
            attackRating: categoryAverage(.forward),
            midfieldRating: categoryAverage(.midfielder),
            defenceRating: defenceRating,
            goalkeepingRating: goalkeepingRating,
            pace: average(\.pace),
            shooting: average(\.shooting),
            passing: average(\.passing),
            dribbling: average(\.dribbling),
            defending: average(\.defending),
            physical: average(\.physical),
            topPlayers: squad.sorted { $0.overallRating > $1.overallRating }.prefix(3).map { $0 }
        )
    }

    static func compare(clubA: Club, clubB: Club, allPlayers: [Player]) -> TeamComparisonResult {
        let a = profile(for: clubA, players: allPlayers)
        let b = profile(for: clubB, players: allPlayers)

        let rows: [TeamComparisonRow] = [
            TeamComparisonRow(id: "overall", name: "Average Overall", symbolName: "star.fill", valueA: a.averageOverall, valueB: b.averageOverall, isWholeNumber: false),
            TeamComparisonRow(id: "potential", name: "Average Potential", symbolName: "arrow.up.circle.fill", valueA: a.averagePotential, valueB: b.averagePotential, isWholeNumber: false),
            TeamComparisonRow(id: "attack", name: "Attack Rating", symbolName: "target", valueA: a.attackRating, valueB: b.attackRating, isWholeNumber: false),
            TeamComparisonRow(id: "midfield", name: "Midfield Rating", symbolName: "arrow.left.arrow.right.circle.fill", valueA: a.midfieldRating, valueB: b.midfieldRating, isWholeNumber: false),
            TeamComparisonRow(id: "defence", name: "Defence Rating", symbolName: "shield.fill", valueA: a.defenceRating, valueB: b.defenceRating, isWholeNumber: false),
            TeamComparisonRow(id: "keeper", name: "Goalkeeping", symbolName: "hand.raised.fill", valueA: a.goalkeepingRating, valueB: b.goalkeepingRating, isWholeNumber: false),
            TeamComparisonRow(id: "pace", name: "Pace", symbolName: "bolt.fill", valueA: a.pace, valueB: b.pace, isWholeNumber: false),
            TeamComparisonRow(id: "shooting", name: "Shooting", symbolName: "target", valueA: a.shooting, valueB: b.shooting, isWholeNumber: false),
            TeamComparisonRow(id: "passing", name: "Passing", symbolName: "arrow.left.arrow.right", valueA: a.passing, valueB: b.passing, isWholeNumber: false),
            TeamComparisonRow(id: "dribbling", name: "Dribbling", symbolName: "figure.flexibility", valueA: a.dribbling, valueB: b.dribbling, isWholeNumber: false),
            TeamComparisonRow(id: "defending", name: "Defending", symbolName: "shield", valueA: a.defending, valueB: b.defending, isWholeNumber: false),
            TeamComparisonRow(id: "physical", name: "Physical", symbolName: "dumbbell.fill", valueA: a.physical, valueB: b.physical, isWholeNumber: false),
            TeamComparisonRow(id: "age", name: "Average Age", symbolName: "calendar", valueA: a.averageAge, valueB: b.averageAge, isWholeNumber: false),
            TeamComparisonRow(id: "squad", name: "Squad Size", symbolName: "person.3.fill", valueA: Double(a.squadSize), valueB: Double(b.squadSize), isWholeNumber: true)
        ]

        let winner: ComparisonWinner
        if abs(a.averageOverall - b.averageOverall) < 0.05 {
            winner = .even
        } else {
            winner = a.averageOverall > b.averageOverall ? .playerA : .playerB
        }

        let insight: String
        switch winner {
        case .playerA:
            insight = "\(clubA.name) has the higher average overall rating (\(String(format: "%.1f", a.averageOverall)) against \(String(format: "%.1f", b.averageOverall)))."
        case .playerB:
            insight = "\(clubB.name) has the higher average overall rating (\(String(format: "%.1f", b.averageOverall)) against \(String(format: "%.1f", a.averageOverall)))."
        case .even:
            insight = "\(clubA.name) and \(clubB.name) have the same average overall rating."
        }

        return TeamComparisonResult(teamA: a, teamB: b, rows: rows, winner: winner, insight: insight)
    }
}
