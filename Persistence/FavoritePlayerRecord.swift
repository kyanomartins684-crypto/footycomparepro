//
//  FavoritePlayerRecord.swift
//  FootyComparePro
//

import Foundation
import SwiftData

/// A persisted favorite player. The full player snapshot is stored as JSON so
/// favorites keep working even if the bundled database changes.
@Model
final class FavoritePlayerRecord {
    @Attribute(.unique) var playerID: String
    var playerName: String
    var positionRaw: String
    var overallRating: Int
    var isCustomPlayer: Bool
    var addedAt: Date
    var snapshotJSON: String

    init(
        playerID: String,
        playerName: String,
        positionRaw: String,
        overallRating: Int,
        isCustomPlayer: Bool,
        addedAt: Date = Date(),
        snapshotJSON: String
    ) {
        self.playerID = playerID
        self.playerName = playerName
        self.positionRaw = positionRaw
        self.overallRating = overallRating
        self.isCustomPlayer = isCustomPlayer
        self.addedAt = addedAt
        self.snapshotJSON = snapshotJSON
    }
}