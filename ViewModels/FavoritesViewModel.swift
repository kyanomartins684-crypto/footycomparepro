//
//  FavoritesViewModel.swift
//  FootyComparePro

import Foundation
import Observation
import SwiftData

/// Drives the favorites screen: list, sort, export.
@MainActor
@Observable
final class FavoritesViewModel {

    private let container: AppContainer

    var viewMode: PlayerViewMode {
        get { container.settingsService.defaultViewMode }
        set {
            container.settingsService.defaultViewMode = newValue
            favoritesCache = nil
        }
    }

    var sortOption: PlayerSortOption {
        get { container.settingsService.favoritesSort }
        set {
            container.settingsService.favoritesSort = newValue
            favoritesCache = nil
        }
    }

    var isExportingCSV = false
    var exportDocument: ExportDocument?

    private var favoritesCache: [Player]?

    init(container: AppContainer) {
        self.container = container
    }

    var favorites: [Player] {
        if let cached = favoritesCache { return cached }
        let result = container.favoritesService.favoritePlayers()
            .sorted(by: sortOption.areInIncreasingOrder)
        favoritesCache = result
        return result
    }

    var count: Int { favorites.count }

    func refresh() {
        container.favoritesService.refresh()
        favoritesCache = nil
    }

    func prepareBulkExport() {
        guard container.subscriptionManager.isPremium else {
            container.appState.isShowingPaywall = true
            return
        }
        let players = favorites
        guard !players.isEmpty else { return }
        exportDocument = ExportDocument(content: ExportService.playersCSV(players))
        isExportingCSV = true
    }
}
