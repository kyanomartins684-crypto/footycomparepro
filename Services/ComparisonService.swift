//
//  ComparisonService.swift
//  FootyComparePro
//

import Foundation
import Observation

/// Business logic for player comparisons.
@MainActor
protocol ComparisonServiceProtocol {
    func computeComparison(playerA: Player, playerB: Player) -> ComparisonResult
    func similarityScore(between a: Player, and b: Player) -> Double
    func similarPlayers(to player: Player, in players: [Player], limit: Int) -> [Player]
    func recordView(playerID: String)
    func recentPlayers(in players: [Player], limit: Int) -> [Player]
}

/// Deterministic comparison engine and a small in-memory history of recently
/// viewed players.
@MainActor
@Observable
final class ComparisonService: ComparisonServiceProtocol {

    private(set) var recentPlayerIDs: [String] = []

    private let maxRecentPlayers = 8

    // MARK: - Scoring

    /// Fair comparison score (0–99).
    /// - Outfield vs outfield: 30% overall, 70% average of six attributes.
    /// - Goalkeeper vs goalkeeper: 50% overall, 50% goalkeeping.
    /// - Mixed roles: overall rating only (roles differ).
    func score(for player: Player, against other: Player) -> (score: Double, isDifferentRoles: Bool) {
        let differentRoles = player.isGoalkeeper != other.isGoalkeeper
        guard !differentRoles else {
            return (Double(player.overallRating), true)
        }
        if player.isGoalkeeper {
            return (0.5 * Double(player.overallRating) + 0.5 * Double(player.goalkeeping), false)
        }
        return (0.3 * Double(player.overallRating) + 0.7 * player.averageOutfieldAttribute, false)
    }

    func computeComparison(playerA: Player, playerB: Player) -> ComparisonResult {
        let (scoreA, differentRoles) = score(for: playerA, against: playerB)
        let (scoreB, _) = score(for: playerB, against: playerA)
        let difference = scoreA - scoreB

        let winner: ComparisonWinner
        if abs(difference) < 0.01 {
            winner = .even
        } else {
            winner = difference > 0 ? .playerA : .playerB
        }

        let rows = buildRows(playerA: playerA, playerB: playerB)
        let insight = buildInsight(
            playerA: playerA, playerB: playerB,
            winner: winner, rows: rows, differentRoles: differentRoles
        )

        return ComparisonResult(
            playerA: playerA,
            playerB: playerB,
            scoreA: scoreA,
            scoreB: scoreB,
            winner: winner,
            scoreDifference: abs(difference),
            insight: insight,
            algorithmDescription: algorithmDescription(differentRoles: differentRoles),
            rows: rows,
            isDifferentRoles: differentRoles
        )
    }

    // MARK: - Similarity

    func similarityScore(between a: Player, and b: Player) -> Double {
        let attributes: [KeyPath<Player, Int>] = [
            \.pace, \.shooting, \.passing, \.dribbling,
            \.defending, \.physical, \.goalkeeping
        ]
        let totalDifference = attributes.reduce(0.0) { partial, keyPath in
            partial + Double(abs(a[keyPath: keyPath] - b[keyPath: keyPath]))
        }
        let averageDifference = totalDifference / Double(attributes.count)
        let statSimilarity = max(0, 100 - averageDifference)

        var positionBonus = 0.0
        if a.position == b.position {
            positionBonus = 20
        } else if a.position.category == b.position.category {
            positionBonus = 10
        }
        return min(100, statSimilarity * 0.8 + positionBonus)
    }

    func similarPlayers(to player: Player, in players: [Player], limit: Int) -> [Player] {
        players
            .filter { $0.id != player.id }
            .map { candidate in (candidate, similarityScore(between: player, and: candidate)) }
            .sorted { $0.1 > $1.1 }
            .prefix(limit)
            .map(\.0)
    }

    // MARK: - Recent history

    func recordView(playerID: String) {
        recentPlayerIDs.removeAll { $0 == playerID }
        recentPlayerIDs.insert(playerID, at: 0)
        if recentPlayerIDs.count > maxRecentPlayers {
            recentPlayerIDs.removeLast(recentPlayerIDs.count - maxRecentPlayers)
        }
    }

    func recentPlayers(in players: [Player], limit: Int) -> [Player] {
        recentPlayerIDs.compactMap { id in players.first { $0.id == id } }.prefix(limit).map { $0 }
    }

    // MARK: - Private helpers

    /// A metric shown in a comparison table row.
    private enum ComparisonMetric: CaseIterable {
        case overall, potential, pace, shooting, passing, dribbling, defending, physical, goalkeeping

        var displayName: String {
            switch self {
            case .overall: "Overall"
            case .potential: "Potential"
            case .pace: "Pace"
            case .shooting: "Shooting"
            case .passing: "Passing"
            case .dribbling: "Dribbling"
            case .defending: "Defending"
            case .physical: "Physical"
            case .goalkeeping: "Goalkeeping"
            }
        }

        var symbolName: String {
            switch self {
            case .overall: "star.fill"
            case .potential: "arrow.up.circle.fill"
            case .pace: "bolt.fill"
            case .shooting: "target"
            case .passing: "arrow.left.arrow.right.circle.fill"
            case .dribbling: "figure.flexibility"
            case .defending: "shield.fill"
            case .physical: "dumbbell.fill"
            case .goalkeeping: "hand.raised.fill"
            }
        }
    }

    private func buildRows(playerA: Player, playerB: Player) -> [AttributeComparisonRow] {
        var metrics: [ComparisonMetric] = [.overall, .potential, .pace, .shooting, .passing, .dribbling, .defending, .physical]
        if playerA.isGoalkeeper || playerB.isGoalkeeper {
            metrics.append(.goalkeeping)
        }
        return metrics.map { metric in
            let valueA = value(of: metric, for: playerA)
            let valueB = value(of: metric, for: playerB)
            let leader: ComparisonLeader
            if valueA > valueB {
                leader = .playerA
            } else if valueB > valueA {
                leader = .playerB
            } else {
                leader = .tie
            }
            return AttributeComparisonRow(
                attributeName: metric.displayName,
                symbolName: metric.symbolName,
                valueA: valueA,
                valueB: valueB,
                leader: leader
            )
        }
    }

    private func value(of metric: ComparisonMetric, for player: Player) -> Int {
        switch metric {
        case .overall: player.overallRating
        case .potential: player.potentialRating
        case .pace: player.pace
        case .shooting: player.shooting
        case .passing: player.passing
        case .dribbling: player.dribbling
        case .defending: player.defending
        case .physical: player.physical
        case .goalkeeping: player.goalkeeping
        }
    }

    private func algorithmDescription(differentRoles: Bool) -> String {
        if differentRoles {
            return """
            These players have different roles (goalkeeper vs outfield), so the \
            winner is decided by overall rating only: 100% Overall.
            """
        }
        return """
        Outfield players: 30% Overall + 70% average of Pace, Shooting, Passing, \
        Dribbling, Defending and Physical. Goalkeepers: 50% Overall + 50% Goalkeeping.
        """
    }

    private func buildInsight(
        playerA: Player,
        playerB: Player,
        winner: ComparisonWinner,
        rows: [AttributeComparisonRow],
        differentRoles: Bool
    ) -> String {
        if differentRoles {
            return "\(playerA.displayName) and \(playerB.displayName) play very different roles, so a direct attribute comparison is not meaningful. The winner is decided by overall rating only."
        }
        let leadingA = rows.filter { $0.leader == .playerA }
        let leadingB = rows.filter { $0.leader == .playerB }
        switch winner {
        case .playerA:
            return "\(playerA.displayName) takes the match, leading in \(describeLeads(leadingA)). \(describeTrailing(playerB.displayName, leads: leadingB))"
        case .playerB:
            return "\(playerB.displayName) takes the match, leading in \(describeLeads(leadingB)). \(describeTrailing(playerA.displayName, leads: leadingA))"
        case .even:
            return "An even match — \(playerA.displayName) and \(playerB.displayName) are remarkably close across the board."
        }
    }

    /// Lists every attribute the winner leads in, largest gap first.
    private func describeLeads(_ rows: [AttributeComparisonRow]) -> String {
        let ordered = rows.sorted { abs($0.difference) > abs($1.difference) }
        let parts = ordered.map { "\($0.attributeName) (+\(abs($0.difference)))" }
        return joinedList(parts)
    }

    private func describeTrailing(_ name: String, leads rows: [AttributeComparisonRow]) -> String {
        if rows.isEmpty {
            return "\(name) does not lead in any attribute."
        }
        return "\(name) leads in \(joinedList(rows.map(\.attributeName)))."
    }

    private func joinedList(_ items: [String]) -> String {
        switch items.count {
        case 0:
            return "no attribute"
        case 1:
            return items[0]
        default:
            let head = items.dropLast().joined(separator: ", ")
            return "\(head) and \(items[items.count - 1])"
        }
    }
}