//
//  PlayerRepository.swift
//  FootyComparePro
//

import Foundation
import Observation

/// Provides access to every player the app knows about: bundled players plus
/// user-created custom players.
@MainActor
protocol PlayerRepositoryProtocol: AnyObject {
    var bundledPlayers: [Player] { get }
    var customPlayers: [Player] { get }
    var clubs: [Club] { get }
    var leagues: [League] { get }
    var loadError: PlayerDataError? { get }

    /// Bundled + custom players.
    func combinedPlayers() -> [Player]
    func player(id: String) -> Player?
    func retryLoading()
}

/// Cached, observable repository over the bundled JSON database and the
/// SwiftData custom-player store.
@MainActor
@Observable
final class PlayerRepository: PlayerRepositoryProtocol {

    private let customPlayerService: CustomPlayerService

    private(set) var bundledPlayers: [Player] = []
    private(set) var customPlayers: [Player] = []
    private(set) var clubs: [Club] = []
    private(set) var leagues: [League] = []
    private(set) var loadError: PlayerDataError?

    private var didAttemptLoad = false

    init(customPlayerService: CustomPlayerService) {
        self.customPlayerService = customPlayerService
    }

    /// Loads the bundled database once. Safe to call repeatedly.
    func loadIfNeeded() {
        guard !didAttemptLoad else { return }
        didAttemptLoad = true
        do {
            bundledPlayers = try PlayerDataService.loadPlayers()
            clubs = try PlayerDataService.loadClubs()
            leagues = try PlayerDataService.loadLeagues()
        } catch let error as PlayerDataError {
            loadError = error
        } catch {
            loadError = .invalidData(error.localizedDescription)
        }
        refreshCustomPlayers()
    }

    func retryLoading() {
        didAttemptLoad = false
        loadError = nil
        loadIfNeeded()
    }

    /// Re-reads custom players from SwiftData. Call after creating, editing or
    /// deleting a custom player so the combined database stays fresh.
    func refreshCustomPlayers() {
        customPlayerService.refresh()
        customPlayers = customPlayerService.players
    }

    func combinedPlayers() -> [Player] {
        loadIfNeeded()
        return bundledPlayers + customPlayers
    }

    func player(id: String) -> Player? {
        combinedPlayers().first { $0.id == id }
    }

    func players(ids: [String]) -> [Player] {
        let all = combinedPlayers()
        return ids.compactMap { id in all.first { $0.id == id } }
    }
}