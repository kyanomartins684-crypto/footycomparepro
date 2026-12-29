//
//  PlayerDataService.swift
//  FootyComparePro
//

import Foundation

/// Errors produced while loading the bundled JSON database.
enum PlayerDataError: LocalizedError {
    case fileNotFound(String)
    case decodingFailed(String, underlying: Error)
    case invalidData(String)

    var errorDescription: String? {
        switch self {
        case .fileNotFound(let name):
            "The bundled resource “\(name)” could not be found."
        case .decodingFailed(let name, let underlying):
            "The bundled resource “\(name)” could not be decoded: \(underlying.localizedDescription)"
        case .invalidData(let message):
            "The bundled player database is invalid: \(message)"
        }
    }

    var recoverySuggestion: String? {
        switch self {
        case .fileNotFound:
            "Make sure players.json, clubs.json and leagues.json are included in the app bundle."
        case .decodingFailed:
            "Check the JSON structure against the model definitions, then try again."
        case .invalidData:
            "Every player must reference a club and league that exist in the bundled resources."
        }
    }
}

/// Loads and decodes the bundled JSON resources. Stateless and directly
/// testable; caching lives in `PlayerRepository`.
enum PlayerDataService {

    static func loadPlayers(from bundle: Bundle = .main) throws -> [Player] {
        try decode("players", from: bundle)
    }

    static func loadClubs(from bundle: Bundle = .main) throws -> [Club] {
        try decode("clubs", from: bundle)
    }

    static func loadLeagues(from bundle: Bundle = .main) throws -> [League] {
        try decode("leagues", from: bundle)
    }

    private static func decode<T: Decodable>(_ name: String, from bundle: Bundle) throws -> T {
        guard let url = bundle.url(forResource: name, withExtension: "json") else {
            throw PlayerDataError.fileNotFound("\(name).json")
        }
        do {
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode(T.self, from: data)
        } catch let error as PlayerDataError {
            throw error
        } catch {
            throw PlayerDataError.decodingFailed(name, underlying: error)
        }
    }
}