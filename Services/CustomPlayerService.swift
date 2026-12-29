//
//  CustomPlayerService.swift
//  FootyComparePro
//

import Foundation
import Observation
import SwiftData

// MARK: - Errors

/// Validation errors produced by `CustomPlayerValidator`.
enum ValidationError: LocalizedError, Equatable {
    case requiredField(String)
    case invalidRange(String)
    case potentialBelowOverall
    case invalidLength(String)

    var errorDescription: String? {
        switch self {
        case .requiredField(let field):
            "\(field) cannot be empty."
        case .invalidRange(let message):
            message
        case .potentialBelowOverall:
            "Potential cannot be lower than Overall."
        case .invalidLength(let field):
            "\(field) is too long. Keep it under 80 characters."
        }
    }

    var recoverySuggestion: String? {
        switch self {
        case .requiredField:
            "Fill in the highlighted field and try again."
        case .invalidRange:
            "Adjust the value so it falls inside the allowed range."
        case .potentialBelowOverall:
            "Raise Potential to match Overall, or confirm that you want a lower ceiling."
        case .invalidLength:
            "Shorten the text and try again."
        }
    }
}

/// Errors raised while saving or deleting SwiftData records.
enum PersistenceError: LocalizedError {
    case saveFailed(Error)
    case fetchFailed(Error)
    case deleteFailed(Error)

    var errorDescription: String? {
        switch self {
        case .saveFailed(let error):
            "Your changes could not be saved: \(error.localizedDescription)"
        case .fetchFailed(let error):
            "Saved data could not be loaded: \(error.localizedDescription)"
        case .deleteFailed(let error):
            "The item could not be deleted: \(error.localizedDescription)"
        }
    }

    var recoverySuggestion: String? {
        "Try again. If the problem persists, restart the app."
    }
}

// MARK: - Form

/// All editable fields of a custom player, as a plain value type.
struct CustomPlayerForm {
    var firstName = ""
    var lastName = ""
    var age = 21
    var nationality = ""
    var nationalityFlagEmoji = "🌍"
    var clubName = ""
    var leagueName = ""
    var primaryPosition: PlayerPosition?
    var secondaryPosition: PlayerPosition?
    var shirtNumber = 10
    var clubColorHex = "#0E7AC4"
    var overallRating = 70
    var potentialRating = 78
    var pace = 70
    var shooting = 70
    var passing = 70
    var dribbling = 70
    var defending = 70
    var physical = 70
    var goalkeeping = 10
    var heightCentimeters = 180
    var weightKilograms = 75
    var preferredFoot = "Right"
    var profileSymbolName = "figure.soccer"
    var biography = ""
    var strengths: [String] = []
    var weaknesses: [String] = []
    var playStyleTags: [String] = []
}

// MARK: - Validator

/// Pure validation logic, fully unit-testable.
enum CustomPlayerValidator {

    /// Throws the first validation error found. Pass
    /// `allowLowPotential: true` after the user confirms an unusual choice.
    static func validate(_ form: CustomPlayerForm, allowLowPotential: Bool = false) throws {
        guard !form.firstName.trimmingCharacters(in: .whitespaces).isEmpty else {
            throw ValidationError.requiredField("First name")
        }
        guard !form.lastName.trimmingCharacters(in: .whitespaces).isEmpty else {
            throw ValidationError.requiredField("Last name")
        }
        guard !form.clubName.trimmingCharacters(in: .whitespaces).isEmpty else {
            throw ValidationError.requiredField("Club")
        }
        guard form.primaryPosition != nil else {
            throw ValidationError.requiredField("Primary position")
        }
        guard form.firstName.count <= 80, form.lastName.count <= 80 else {
            throw ValidationError.invalidLength("Name")
        }
        guard (16...45).contains(form.age) else {
            throw ValidationError.invalidRange("Age must be between 16 and 45.")
        }
        guard (1...99).contains(form.shirtNumber) else {
            throw ValidationError.invalidRange("Shirt number must be between 1 and 99.")
        }
        guard (150...220).contains(form.heightCentimeters) else {
            throw ValidationError.invalidRange("Height must be between 150 and 220 cm.")
        }
        guard (45...120).contains(form.weightKilograms) else {
            throw ValidationError.invalidRange("Weight must be between 45 and 120 kg.")
        }
        guard (1...99).contains(form.overallRating),
              (1...99).contains(form.potentialRating) else {
            throw ValidationError.invalidRange("Ratings must be between 1 and 99.")
        }
        guard allowLowPotential || form.potentialRating >= form.overallRating else {
            throw ValidationError.potentialBelowOverall
        }
    }
}

// MARK: - Service

/// Creates, edits, deletes and lists custom players in SwiftData.
@MainActor
@Observable
final class CustomPlayerService {

    private let context: ModelContext

    private(set) var records: [CustomPlayerRecord] = []

    var players: [Player] {
        records.map(\.player)
    }

    var count: Int { records.count }

    init(context: ModelContext) {
        self.context = context
        refresh()
    }

    /// Re-fetches custom players from SwiftData.
    func refresh() {
        let descriptor = FetchDescriptor<CustomPlayerRecord>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        records = (try? context.fetch(descriptor)) ?? []
    }

    func record(withID id: String) -> CustomPlayerRecord? {
        records.first { $0.id.uuidString == id }
    }

    func record(forPlayerID playerID: String) -> CustomPlayerRecord? {
        records.first { "custom-\($0.id.uuidString)" == playerID }
    }

    @discardableResult
    func createPlayer(from form: CustomPlayerForm) throws -> CustomPlayerRecord {
        try CustomPlayerValidator.validate(form)
        let record = CustomPlayerRecord(
            firstName: form.firstName.trimmingCharacters(in: .whitespaces),
            lastName: form.lastName.trimmingCharacters(in: .whitespaces),
            age: form.age,
            nationality: form.nationality,
            nationalityFlagEmoji: form.nationalityFlagEmoji,
            clubName: form.clubName.trimmingCharacters(in: .whitespaces),
            leagueName: form.leagueName,
            positionRaw: form.primaryPosition?.rawValue ?? PlayerPosition.centralMidfielder.rawValue,
            secondaryPositionRaw: form.secondaryPosition?.rawValue,
            shirtNumber: form.shirtNumber,
            clubColorHex: form.clubColorHex,
            overallRating: form.overallRating,
            potentialRating: form.potentialRating,
            pace: form.pace,
            shooting: form.shooting,
            passing: form.passing,
            dribbling: form.dribbling,
            defending: form.defending,
            physical: form.physical,
            goalkeeping: form.goalkeeping,
            heightCentimeters: form.heightCentimeters,
            weightKilograms: form.weightKilograms,
            preferredFoot: form.preferredFoot,
            profileSymbolName: form.profileSymbolName,
            biography: form.biography,
            strengths: form.strengths,
            weaknesses: form.weaknesses,
            playStyleTags: form.playStyleTags
        )
        context.insert(record)
        try save()
        refresh()
        return record
    }

    func updatePlayer(_ record: CustomPlayerRecord, with form: CustomPlayerForm) throws {
        try CustomPlayerValidator.validate(form)
        record.firstName = form.firstName.trimmingCharacters(in: .whitespaces)
        record.lastName = form.lastName.trimmingCharacters(in: .whitespaces)
        record.age = form.age
        record.nationality = form.nationality
        record.nationalityFlagEmoji = form.nationalityFlagEmoji
        record.clubName = form.clubName.trimmingCharacters(in: .whitespaces)
        record.leagueName = form.leagueName
        record.positionRaw = form.primaryPosition?.rawValue ?? record.positionRaw
        record.secondaryPositionRaw = form.secondaryPosition?.rawValue
        record.shirtNumber = form.shirtNumber
        record.clubColorHex = form.clubColorHex
        record.overallRating = form.overallRating
        record.potentialRating = form.potentialRating
        record.pace = form.pace
        record.shooting = form.shooting
        record.passing = form.passing
        record.dribbling = form.dribbling
        record.defending = form.defending
        record.physical = form.physical
        record.goalkeeping = form.goalkeeping
        record.heightCentimeters = form.heightCentimeters
        record.weightKilograms = form.weightKilograms
        record.preferredFoot = form.preferredFoot
        record.profileSymbolName = form.profileSymbolName
        record.biography = form.biography
        record.strengths = form.strengths
        record.weaknesses = form.weaknesses
        record.playStyleTags = form.playStyleTags
        try save()
        refresh()
    }

    func deletePlayer(_ record: CustomPlayerRecord) {
        context.delete(record)
        do {
            try save()
        } catch {
            // Keep the record in memory so the user can retry.
            refresh()
        }
        refresh()
    }

    func clearAll() {
        for record in records {
            context.delete(record)
        }
        try? save()
        refresh()
    }

    private func save() throws {
        do {
            try context.save()
        } catch {
            throw PersistenceError.saveFailed(error)
        }
    }
}