//
//  ManagerModels.swift
//  FootyComparePro
//
//  Data for Manager mode. League tables, scores, transfers and trophies in
//  this mode are simulated by the app. They are not real match results.
//

import Foundation

struct ManagerTableRow: Codable, Identifiable, Hashable, Sendable {
    var clubName: String

    var id: String { clubName }

    var played = 0
    var won = 0
    var drawn = 0
    var lost = 0
    var goalsFor = 0
    var goalsAgainst = 0
    var points = 0

    var goalDifference: Int { goalsFor - goalsAgainst }
}

struct ManagerMatchResult: Codable, Identifiable, Hashable, Sendable {
    var id = UUID()
    var season: Int
    var round: Int
    var home: String
    var away: String
    var homeGoals: Int
    var awayGoals: Int

    var scoreLine: String { "\(home) \(homeGoals) - \(awayGoals) \(away)" }
}

/// One finished season in a manager career (simulated).
struct ManagerSeasonRecord: Codable, Identifiable, Hashable, Sendable {
    var id = UUID()
    var seasonNumber: Int
    var clubName: String
    var leagueName: String
    var position: Int
    var points: Int
    var won: Int
    var drawn: Int
    var lost: Int
    var trophyLabel: String?
}

struct ManagerSave: Codable, Sendable {
    var clubName: String
    var leagueName: String
    var seasonNumber: Int
    var roundIndex: Int
    var budget: Double
    var formationRaw: String
    var lineup: [String: String]
    var table: [ManagerTableRow]
    var results: [ManagerMatchResult]
    var squadIDs: [String]
    var trophies: [String]
    /// Optional so old saves still load.
    var seasonHistory: [ManagerSeasonRecord]? = nil
    var isRetired: Bool? = nil
}
