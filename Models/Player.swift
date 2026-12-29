//
//  Player.swift
//  FootyComparePro
//

import Foundation
import SwiftUI

/// A football player. All bundled players are decoded from `players.json`;
/// custom players are built from the same shape and persisted in SwiftData.
struct Player: Codable, Identifiable, Hashable, Sendable {

    // MARK: - Identity

    let id: String
    var firstName: String
    var lastName: String
    var age: Int
    var nationality: String
    var nationalityFlagEmoji: String

    // MARK: - Team

    var club: String
    var league: String
    var position: PlayerPosition
    var secondaryPosition: PlayerPosition?
    var shirtNumber: Int
    var clubColorHex: String

    // MARK: - Ratings

    var overallRating: Int
    var potentialRating: Int
    var pace: Int
    var shooting: Int
    var passing: Int
    var dribbling: Int
    var defending: Int
    var physical: Int
    var goalkeeping: Int

    // MARK: - Optional match data (only present when the data set has it)

    /// Minutes played, goals and assists used for per-90 stats. They stay
    /// `nil` when the bundled data has no match record for the player.
    var seasonMinutes: Int? = nil
    var seasonGoals: Int? = nil
    var seasonAssists: Int? = nil

    // MARK: - Physical

    var heightCentimeters: Int
    var weightKilograms: Int
    var preferredFoot: String

    // MARK: - Profile

    var profileSymbolName: String
    var biography: String
    var isFeatured: Bool
    var marketValueLabel: String
    var contractStatus: String
    var playStyleTags: [String]
    var strengths: [String]
    var weaknesses: [String]

    // MARK: - Display

    var displayName: String { "\(firstName) \(lastName)" }

    /// Short spoken summary for VoiceOver.
    var accessibilitySummary: String {
        "\(displayName), \(position.rawValue), overall \(overallRating), \(club)"
    }

    var initials: String {
        let first = firstName.first.map(String.init) ?? ""
        let last = lastName.first.map(String.init) ?? ""
        return "\(first)\(last)".uppercased()
    }

    var positionAbbreviation: String { position.abbreviation }

    var formattedHeight: String { "\(heightCentimeters) cm" }

    var formattedWeight: String { "\(weightKilograms) kg" }

    /// True when the player was created by the user (custom player IDs are
    /// prefixed with `custom-`).
    var isCustomPlayer: Bool { id.hasPrefix("custom-") }

    // MARK: - Derived ratings

    var isGoalkeeper: Bool { position == .goalkeeper }
    var isOutfieldPlayer: Bool { !isGoalkeeper }

    /// Average of the six outfield attributes.
    var averageOutfieldAttribute: Double {
        Double(pace + shooting + passing + dribbling + defending + physical) / 6.0
    }

    /// Per-90 stats. Returns `nil` when the data set has no minutes played.
    var per90Stats: Per90Stats? {
        Per90Stats(minutes: seasonMinutes, goals: seasonGoals, assists: seasonAssists)
    }

    var ratingCategory: RatingCategory { RatingCategory.category(for: overallRating) }

    var ratingColor: Color { AppTheme.color(for: overallRating) }

    var primaryAttributes: [PlayerAttribute] {
        [
            PlayerAttribute(key: .pace, value: pace),
            PlayerAttribute(key: .shooting, value: shooting),
            PlayerAttribute(key: .passing, value: passing),
            PlayerAttribute(key: .dribbling, value: dribbling),
            PlayerAttribute(key: .defending, value: defending),
            PlayerAttribute(key: .physical, value: physical)
        ]
    }

    var allAttributesIncludingGoalkeeping: [PlayerAttribute] {
        primaryAttributes + [PlayerAttribute(key: .goalkeeping, value: goalkeeping)]
    }

    /// Everything the global search should match against.
    var searchableText: String {
        [
            displayName, club, league, nationality,
            position.displayName, secondaryPosition?.displayName ?? "",
            playStyleTags.joined(separator: " "),
            strengths.joined(separator: " "),
            weaknesses.joined(separator: " ")
        ]
        .joined(separator: " ")
    }

    func matchesSearch(_ query: String) -> Bool {
        searchableText.matchesSearch(query)
    }

    // MARK: - Sample factory (used by tests and previews)

    static func sample(
        id: String = "sample-1",
        firstName: String = "Kai",
        lastName: String = "Monteiro",
        age: Int = 24,
        nationality: String = "Portugal",
        nationalityFlagEmoji: String = "🇵🇹",
        club: String = "Praia City FC",
        league: String = "Atlantic Premier Division",
        position: PlayerPosition = .rightWinger,
        secondaryPosition: PlayerPosition? = .attackingMidfielder,
        shirtNumber: Int = 7,
        overallRating: Int = 87,
        potentialRating: Int = 91,
        pace: Int = 94,
        shooting: Int = 81,
        passing: Int = 83,
        dribbling: Int = 92,
        defending: Int = 49,
        physical: Int = 72,
        goalkeeping: Int = 10,
        heightCentimeters: Int = 178,
        weightKilograms: Int = 72,
        preferredFoot: String = "Right",
        profileSymbolName: String = "figure.run",
        clubColorHex: String = "#0E7AC4",
        biography: String = "A rapid, creative winger.",
        isFeatured: Bool = false,
        marketValueLabel: String = "€72M",
        contractStatus: String = "2028",
        playStyleTags: [String] = ["Speedster"],
        strengths: [String] = ["Pace", "Dribbling"],
        weaknesses: [String] = ["Aerial duels"]
    ) -> Player {
        Player(
            id: id, firstName: firstName, lastName: lastName, age: age,
            nationality: nationality, nationalityFlagEmoji: nationalityFlagEmoji,
            club: club, league: league, position: position,
            secondaryPosition: secondaryPosition, shirtNumber: shirtNumber,
            clubColorHex: clubColorHex, overallRating: overallRating,
            potentialRating: potentialRating, pace: pace, shooting: shooting,
            passing: passing, dribbling: dribbling, defending: defending,
            physical: physical, goalkeeping: goalkeeping,
            heightCentimeters: heightCentimeters, weightKilograms: weightKilograms,
            preferredFoot: preferredFoot, profileSymbolName: profileSymbolName,
            biography: biography, isFeatured: isFeatured,
            marketValueLabel: marketValueLabel, contractStatus: contractStatus,
            playStyleTags: playStyleTags, strengths: strengths,
            weaknesses: weaknesses
        )
    }
}