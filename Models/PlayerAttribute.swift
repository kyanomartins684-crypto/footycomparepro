//
//  PlayerAttribute.swift
//  FootyComparePro
//

import Foundation

/// The measurable attributes a player can have.
enum PlayerAttributeKey: String, Codable, CaseIterable, Identifiable, Hashable, Sendable {
    case pace
    case shooting
    case passing
    case dribbling
    case defending
    case physical
    case goalkeeping

    var id: String { rawValue }

    var displayName: String {
        switch self {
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

/// A single attribute value paired with its key.
struct PlayerAttribute: Identifiable, Hashable, Sendable {
    let key: PlayerAttributeKey
    let value: Int

    var id: String { key.rawValue }
}

/// Performance band used for attributes and overall ratings.
enum RatingCategory: String, Codable, CaseIterable, Identifiable, Hashable, Sendable {
    case elite
    case excellent
    case strong
    case developing
    case limited

    var id: String { rawValue }

    var title: String {
        switch self {
        case .elite: "Elite"
        case .excellent: "Excellent"
        case .strong: "Strong"
        case .developing: "Developing"
        case .limited: "Limited"
        }
    }

    var rangeDescription: String {
        switch self {
        case .elite: "90–99"
        case .excellent: "80–89"
        case .strong: "70–79"
        case .developing: "60–69"
        case .limited: "Below 60"
        }
    }

    var detailDescription: String {
        switch self {
        case .elite: "World-class quality."
        case .excellent: "A high-level performer."
        case .strong: "Reliable and effective."
        case .developing: "Still improving."
        case .limited: "An area to work on."
        }
    }

    static func category(for value: Int) -> RatingCategory {
        switch value {
        case 90...99: .elite
        case 80...89: .excellent
        case 70...79: .strong
        case 60...69: .developing
        default: .limited
        }
    }
}