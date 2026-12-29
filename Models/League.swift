//
//  League.swift
//  FootyComparePro
//

import Foundation

/// A fictional league. Decoded from `leagues.json`.
struct League: Codable, Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    let country: String
    let colorHex: String
    let reputation: Int
    let shortDescription: String
}