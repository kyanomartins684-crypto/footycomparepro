//
//  CareerModels.swift
//  FootyComparePro
//
//  Data for Create My Player career mode. Every match result, rating, goal
//  and assist stored here is simulated by the app. None of it is real data.
//

import Foundation

struct CareerAttributes: Codable, Hashable, Sendable {
    var pace: Int = 55
    var shooting: Int = 45
    var passing: Int = 45
    var dribbling: Int = 50
    var defending: Int = 35
    var physical: Int = 45
    var goalkeeping: Int = 10

    subscript(key: CareerAttributeKey) -> Int {
        get {
            switch key {
            case .pace: pace
            case .shooting: shooting
            case .passing: passing
            case .dribbling: dribbling
            case .defending: defending
            case .physical: physical
            case .goalkeeping: goalkeeping
            }
        }
        set {
            let clamped = min(99, max(1, newValue))
            switch key {
            case .pace: pace = clamped
            case .shooting: shooting = clamped
            case .passing: passing = clamped
            case .dribbling: dribbling = clamped
            case .defending: defending = clamped
            case .physical: physical = clamped
            case .goalkeeping: goalkeeping = clamped
            }
        }
    }
}

enum CareerAttributeKey: String, CaseIterable, Identifiable, Sendable {
    case pace, shooting, passing, dribbling, defending, physical, goalkeeping

    var id: String { rawValue }

    var title: String {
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
        case .passing: "arrow.left.arrow.right"
        case .dribbling: "figure.flexibility"
        case .defending: "shield.fill"
        case .physical: "dumbbell.fill"
        case .goalkeeping: "hand.raised.fill"
        }
    }
}

struct CareerProfile: Codable, Hashable, Sendable {
    var firstName: String
    var lastName: String
    var age: Int
    var position: PlayerPosition
    var nationality: String
    var nationalityFlag: String
    var symbolName: String
    var clubColorHex: String
    var potential: Int
    var attributes: CareerAttributes

    var displayName: String { "\(firstName) \(lastName)".trimmingCharacters(in: .whitespaces) }

    /// Overall is the weighted average of the attributes that matter for the
    /// position. It is a game value, not a real rating.
    var overall: Int {
        let a = attributes
        if position == .goalkeeper {
            return Int(Double(a.goalkeeping) * 0.65 + Double(a.physical) * 0.15 + Double(a.passing) * 0.20)
        }
        switch position {
        case .goalkeeper:
            return a.goalkeeping
        case .centreBack, .leftBack, .rightBack:
            return Int(Double(a.defending) * 0.45 + Double(a.physical) * 0.25 + Double(a.pace) * 0.20 + Double(a.passing) * 0.10)
        case .defensiveMidfielder, .centralMidfielder:
            return Int(Double(a.passing) * 0.35 + Double(a.defending) * 0.25 + Double(a.dribbling) * 0.20 + Double(a.physical) * 0.10 + Double(a.pace) * 0.10)
        case .attackingMidfielder, .leftWinger, .rightWinger:
            return Int(Double(a.dribbling) * 0.30 + Double(a.passing) * 0.25 + Double(a.pace) * 0.25 + Double(a.shooting) * 0.20)
        case .striker:
            return Int(Double(a.shooting) * 0.45 + Double(a.pace) * 0.25 + Double(a.dribbling) * 0.15 + Double(a.physical) * 0.15)
        }
    }
}

struct CareerMatch: Codable, Identifiable, Hashable, Sendable {
    var id = UUID()
    var season: Int
    var matchday: Int
    var opponent: String
    var rating: Double
    var goals: Int
    var assists: Int
    var minutes: Int
}

struct CareerSeasonSummary: Codable, Identifiable, Hashable, Sendable {
    var id = UUID()
    var seasonNumber: Int
    var clubName: String
    var leagueName: String
    var appearances: Int
    var goals: Int
    var assists: Int
    var averageRating: Double
    var awards: [String]
    var nationalCallUp: Bool
    var overallBefore: Int? = nil
    var overallAfter: Int? = nil
}

struct TransferOffer: Codable, Identifiable, Hashable, Sendable {
    var id = UUID()
    var clubName: String
    var leagueName: String
    var wageLabel: String
}

struct CareerSave: Codable, Sendable {
    var profile: CareerProfile
    var retireAge: Int
    var clubName: String
    var leagueName: String
    var seasonNumber: Int
    var trainingSessionsLeft: Int
    var matches: [CareerMatch]
    var seasons: [CareerSeasonSummary]
    var awards: [String]
    var nationalCaps: Int
    var offers: [TransferOffer]
    var retired: Bool

    var seasonMatches: [CareerMatch] {
        matches.filter { $0.season == seasonNumber }
    }

    var seasonGoals: Int { seasonMatches.reduce(0) { $0 + $1.goals } }
    var seasonAssists: Int { seasonMatches.reduce(0) { $0 + $1.assists } }
    var seasonMinutes: Int { seasonMatches.reduce(0) { $0 + $1.minutes } }

    var seasonAverageRating: Double {
        let list = seasonMatches
        guard !list.isEmpty else { return 0 }
        return list.reduce(0) { $0 + $1.rating } / Double(list.count)
    }

    var totalAppearances: Int { matches.count }
    var totalGoals: Int { matches.reduce(0) { $0 + $1.goals } }
    var totalAssists: Int { matches.reduce(0) { $0 + $1.assists } }
    var totalMinutes: Int { matches.reduce(0) { $0 + $1.minutes } }

    var careerAverageRating: Double {
        guard !matches.isEmpty else { return 0 }
        return matches.reduce(0) { $0 + $1.rating } / Double(matches.count)
    }
}
