//
//  PlayerPosition.swift
//  FootyComparePro
//

import Foundation

/// The ten positions available in the player database.
enum PlayerPosition: String, Codable, CaseIterable, Identifiable, Hashable, Sendable {
    case goalkeeper = "Goalkeeper"
    case rightBack = "Right Back"
    case leftBack = "Left Back"
    case centreBack = "Centre Back"
    case defensiveMidfielder = "Defensive Midfielder"
    case centralMidfielder = "Central Midfielder"
    case attackingMidfielder = "Attacking Midfielder"
    case rightWinger = "Right Winger"
    case leftWinger = "Left Winger"
    case striker = "Striker"

    var id: String { rawValue }

    /// Human-readable name, e.g. "Defensive Midfielder".
    var displayName: String { rawValue }

    /// Short label used in badges and tables, e.g. "DM".
    var abbreviation: String {
        switch self {
        case .goalkeeper: "GK"
        case .rightBack: "RB"
        case .leftBack: "LB"
        case .centreBack: "CB"
        case .defensiveMidfielder: "DM"
        case .centralMidfielder: "CM"
        case .attackingMidfielder: "AM"
        case .rightWinger: "RW"
        case .leftWinger: "LW"
        case .striker: "ST"
        }
    }

    /// Broad category used for filtering and chemistry.
    var category: PositionCategory {
        switch self {
        case .goalkeeper: .goalkeeper
        case .rightBack, .leftBack, .centreBack: .defender
        case .defensiveMidfielder, .centralMidfielder, .attackingMidfielder: .midfielder
        case .rightWinger, .leftWinger, .striker: .forward
        }
    }

    var isGoalkeeper: Bool { self == .goalkeeper }
    var isOutfield: Bool { !isGoalkeeper }

    /// Other positions a player with this position can naturally cover.
    var naturalAlternatives: [PlayerPosition] {
        switch self {
        case .goalkeeper: [.goalkeeper]
        case .rightBack: [.leftBack, .centreBack, .defensiveMidfielder]
        case .leftBack: [.rightBack, .centreBack, .defensiveMidfielder]
        case .centreBack: [.rightBack, .leftBack, .defensiveMidfielder]
        case .defensiveMidfielder: [.centralMidfielder, .centreBack]
        case .centralMidfielder: [.defensiveMidfielder, .attackingMidfielder]
        case .attackingMidfielder: [.centralMidfielder, .rightWinger, .leftWinger, .striker]
        case .rightWinger: [.leftWinger, .attackingMidfielder, .striker]
        case .leftWinger: [.rightWinger, .attackingMidfielder, .striker]
        case .striker: [.attackingMidfielder, .rightWinger, .leftWinger]
        }
    }
}

/// Broad on-pitch category for a position.
enum PositionCategory: String, Codable, CaseIterable, Identifiable, Hashable, Sendable {
    case goalkeeper
    case defender
    case midfielder
    case forward

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .goalkeeper: "Goalkeeper"
        case .defender: "Defender"
        case .midfielder: "Midfielder"
        case .forward: "Forward"
        }
    }
}