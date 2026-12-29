//
//  SavedComparisonRecord.swift
//  FootyComparePro
//

import Foundation
import SwiftData

/// A persisted comparison. The whole `ComparisonResult` is snapshotted as JSON
/// so a saved comparison can be reopened and re-exported at any time.
@Model
final class SavedComparisonRecord {
    var id: UUID
    var playerAName: String
    var playerBName: String
    var winnerRaw: String
    var scoreDifferenceA: Double
    var comparisonDate: Date
    var resultJSON: String

    init(
        id: UUID = UUID(),
        playerAName: String,
        playerBName: String,
        winnerRaw: String,
        scoreDifferenceA: Double,
        comparisonDate: Date = Date(),
        resultJSON: String
    ) {
        self.id = id
        self.playerAName = playerAName
        self.playerBName = playerBName
        self.winnerRaw = winnerRaw
        self.scoreDifferenceA = scoreDifferenceA
        self.comparisonDate = comparisonDate
        self.resultJSON = resultJSON
    }

    /// Attempts to decode the stored `ComparisonResult` snapshot.
    var decodedResult: ComparisonResult? {
        guard let data = resultJSON.data(using: .utf8) else { return nil }
        return try? JSONDecoder().decode(ComparisonResult.self, from: data)
    }
}