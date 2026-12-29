//
//  CustomPlayerRecord.swift
//  FootyComparePro
//

import Foundation
import SwiftData

/// A player created by the user. Stored as individual fields so SwiftData can
/// persist and query it; converted to a `Player` for display everywhere else.
@Model
final class CustomPlayerRecord {
    var id: UUID
    var firstName: String
    var lastName: String
    var age: Int
    var nationality: String
    var nationalityFlagEmoji: String
    var clubName: String
    var leagueName: String
    var positionRaw: String
    var secondaryPositionRaw: String?
    var shirtNumber: Int
    var clubColorHex: String
    var overallRating: Int
    var potentialRating: Int
    var pace: Int
    var shooting: Int
    var passing: Int
    var dribbling: Int
    var defending: Int
    var physical: Int
    var goalkeeping: Int
    var heightCentimeters: Int
    var weightKilograms: Int
    var preferredFoot: String
    var profileSymbolName: String
    var biography: String
    var strengths: [String]
    var weaknesses: [String]
    var playStyleTags: [String]
    var createdAt: Date

    init(
        id: UUID = UUID(),
        firstName: String,
        lastName: String,
        age: Int,
        nationality: String,
        nationalityFlagEmoji: String,
        clubName: String,
        leagueName: String,
        positionRaw: String,
        secondaryPositionRaw: String?,
        shirtNumber: Int,
        clubColorHex: String,
        overallRating: Int,
        potentialRating: Int,
        pace: Int,
        shooting: Int,
        passing: Int,
        dribbling: Int,
        defending: Int,
        physical: Int,
        goalkeeping: Int,
        heightCentimeters: Int,
        weightKilograms: Int,
        preferredFoot: String,
        profileSymbolName: String,
        biography: String,
        strengths: [String],
        weaknesses: [String],
        playStyleTags: [String],
        createdAt: Date = Date()
    ) {
        self.id = id
        self.firstName = firstName
        self.lastName = lastName
        self.age = age
        self.nationality = nationality
        self.nationalityFlagEmoji = nationalityFlagEmoji
        self.clubName = clubName
        self.leagueName = leagueName
        self.positionRaw = positionRaw
        self.secondaryPositionRaw = secondaryPositionRaw
        self.shirtNumber = shirtNumber
        self.clubColorHex = clubColorHex
        self.overallRating = overallRating
        self.potentialRating = potentialRating
        self.pace = pace
        self.shooting = shooting
        self.passing = passing
        self.dribbling = dribbling
        self.defending = defending
        self.physical = physical
        self.goalkeeping = goalkeeping
        self.heightCentimeters = heightCentimeters
        self.weightKilograms = weightKilograms
        self.preferredFoot = preferredFoot
        self.profileSymbolName = profileSymbolName
        self.biography = biography
        self.strengths = strengths
        self.weaknesses = weaknesses
        self.playStyleTags = playStyleTags
        self.createdAt = createdAt
    }

    /// Converts this record into the shared `Player` value type.
    var player: Player {
        Player(
            id: "custom-\(id.uuidString)",
            firstName: firstName,
            lastName: lastName,
            age: age,
            nationality: nationality.isEmpty ? "Unknown" : nationality,
            nationalityFlagEmoji: nationalityFlagEmoji.isEmpty ? "🌍" : nationalityFlagEmoji,
            club: clubName,
            league: leagueName,
            position: PlayerPosition(rawValue: positionRaw) ?? .centralMidfielder,
            secondaryPosition: secondaryPositionRaw.flatMap(PlayerPosition.init(rawValue:)),
            shirtNumber: shirtNumber,
            clubColorHex: clubColorHex,
            overallRating: overallRating,
            potentialRating: potentialRating,
            pace: pace,
            shooting: shooting,
            passing: passing,
            dribbling: dribbling,
            defending: defending,
            physical: physical,
            goalkeeping: goalkeeping,
            heightCentimeters: heightCentimeters,
            weightKilograms: weightKilograms,
            preferredFoot: preferredFoot,
            profileSymbolName: profileSymbolName,
            biography: biography,
            isFeatured: false,
            marketValueLabel: "—",
            contractStatus: "Custom",
            playStyleTags: playStyleTags,
            strengths: strengths,
            weaknesses: weaknesses
        )
    }
}