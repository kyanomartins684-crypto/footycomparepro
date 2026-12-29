//
//  SquadRecord.swift
//  FootyComparePro
//

import Foundation
import SwiftData

/// A saved tactical squad: name, formation and slot assignments.
/// Assignments are a `[slotID: playerID]` dictionary encoded as JSON.
@Model
final class SquadRecord {
    var id: UUID
    var name: String
    var formationRaw: String
    var assignmentsJSON: String
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        formationRaw: String,
        assignmentsJSON: String,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.formationRaw = formationRaw
        self.assignmentsJSON = assignmentsJSON
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    /// Decodes the stored assignments dictionary.
    var assignments: [String: String] {
        guard let data = assignmentsJSON.data(using: .utf8),
              let dict = try? JSONDecoder().decode([String: String].self, from: data) else {
            return [:]
        }
        return dict
    }

    /// Encodes an assignments dictionary for storage.
    static func encode(assignments: [String: String]) -> String {
        guard let data = try? JSONEncoder().encode(assignments),
              let string = String(data: data, encoding: .utf8) else {
            return "{}"
        }
        return string
    }
}