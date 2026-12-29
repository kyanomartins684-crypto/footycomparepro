//
//  ComparisonResult.swift
//  FootyComparePro
//

import Foundation

/// Which player won a comparison (or neither).
enum ComparisonWinner: String, Codable, Hashable, Sendable {
    case playerA
    case playerB
    case even

    var title: String {
        switch self {
        case .playerA: "Player A wins"
        case .playerB: "Player B wins"
        case .even: "Even match"
        }
    }
}

/// Which side leads a single stat row.
enum ComparisonLeader: String, Codable, Hashable, Sendable {
    case playerA
    case playerB
    case tie
}

/// One row of a comparison: a single attribute and both values.
struct AttributeComparisonRow: Codable, Identifiable, Hashable, Sendable {
    let attributeName: String
    let symbolName: String
    let valueA: Int
    let valueB: Int
    let leader: ComparisonLeader

    var id: String { attributeName }

    var difference: Int { valueA - valueB }
}

/// The complete, self-contained outcome of comparing two players.
/// Codable so it can be snapshotted into `SavedComparisonRecord`.
struct ComparisonResult: Codable, Identifiable, Hashable, Sendable {
    let id: UUID
    let playerA: Player
    let playerB: Player
    let scoreA: Double
    let scoreB: Double
    let winner: ComparisonWinner
    let scoreDifference: Double
    let insight: String
    let algorithmDescription: String
    let rows: [AttributeComparisonRow]
    let isDifferentRoles: Bool
    let date: Date

    init(
        id: UUID = UUID(),
        playerA: Player,
        playerB: Player,
        scoreA: Double,
        scoreB: Double,
        winner: ComparisonWinner,
        scoreDifference: Double,
        insight: String,
        algorithmDescription: String,
        rows: [AttributeComparisonRow],
        isDifferentRoles: Bool,
        date: Date = Date()
    ) {
        self.id = id
        self.playerA = playerA
        self.playerB = playerB
        self.scoreA = scoreA
        self.scoreB = scoreB
        self.winner = winner
        self.scoreDifference = scoreDifference
        self.insight = insight
        self.algorithmDescription = algorithmDescription
        self.rows = rows
        self.isDifferentRoles = isDifferentRoles
        self.date = date
    }
}