//
//  FavoritesService.swift
//  FootyComparePro
//

import Foundation
import Observation
import SwiftData

/// Persists and resolves favorite players in SwiftData.
@MainActor
@Observable
final class FavoritesService {

    private let context: ModelContext
    private let repository: PlayerRepository

    private(set) var records: [FavoritePlayerRecord] = []

    var count: Int { records.count }

    init(context: ModelContext, repository: PlayerRepository) {
        self.context = context
        self.repository = repository
        refresh()
    }

    /// Re-fetches favorites from SwiftData.
    func refresh() {
        let descriptor = FetchDescriptor<FavoritePlayerRecord>(
            sortBy: [SortDescriptor(\.addedAt, order: .reverse)]
        )
        records = (try? context.fetch(descriptor)) ?? []
    }

    func isFavorite(playerID: String) -> Bool {
        records.contains { $0.playerID == playerID }
    }

    /// Adds or removes a player from favorites. Returns the new state.
    @discardableResult
    func toggleFavorite(_ player: Player) -> Bool {
        if isFavorite(playerID: player.id) {
            removeFavorite(playerID: player.id)
            return false
        } else {
            addFavorite(player)
            return true
        }
    }

    func addFavorite(_ player: Player) {
        guard !isFavorite(playerID: player.id) else { return }
        let snapshot = (try? JSONEncoder().encode(player)).flatMap {
            String(data: $0, encoding: .utf8)
        } ?? "{}"
        let record = FavoritePlayerRecord(
            playerID: player.id,
            playerName: player.displayName,
            positionRaw: player.position.rawValue,
            overallRating: player.overallRating,
            isCustomPlayer: player.isCustomPlayer,
            snapshotJSON: snapshot
        )
        context.insert(record)
        save()
        refresh()
    }

    func removeFavorite(playerID: String) {
        guard let record = records.first(where: { $0.playerID == playerID }) else { return }
        context.delete(record)
        save()
        refresh()
    }

    func clearAll() {
        for record in records {
            context.delete(record)
        }
        save()
        refresh()
    }

    /// Resolves favorite records back into full players. Records whose player
    /// no longer exists fall back to their stored snapshot.
    func favoritePlayers() -> [Player] {
        records.compactMap { record in
            if let live = repository.player(id: record.playerID) {
                return live
            }
            guard let data = record.snapshotJSON.data(using: .utf8) else { return nil }
            return try? JSONDecoder().decode(Player.self, from: data)
        }
    }

    private func save() {
        do {
            try context.save()
        } catch {
            // Non-fatal: favorites still work for this session.
            assertionFailure("Failed to save favorites: \(error)")
        }
    }
}