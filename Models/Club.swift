//
//  Club.swift
//  FootyComparePro
//

import Foundation

/// A fictional club. Decoded from `clubs.json`.
struct Club: Codable, Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let league: String
    let city: String
    let foundedYear: Int
    let stadiumName: String
    let colorHex: String
}