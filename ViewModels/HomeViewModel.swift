//
//  HomeViewModel.swift
//  FootyComparePro

import Foundation
import Observation
import SwiftData

/// Drives the Player Database dashboard: search, filters, sorting, summary
/// counts and current selection.
@MainActor
@Observable
final class HomeViewModel {

    // MARK: - Dependencies

    private let container: AppContainer

    // MARK: - Selection

    var selectedPlayerID: String?

    // MARK: - Display

    var sortOption: PlayerSortOption {
        didSet {
            guard sortOption != oldValue else { return }
            container.settingsService.defaultSort = sortOption
        }
    }
    var viewMode: PlayerViewMode

    // MARK: - Filters

    var filterPosition: PlayerPosition? {
        didSet {
            guard filterPosition != oldValue else { return }
            container.settingsService.set(filterPosition?.rawValue, for: .filterPosition)
        }
    }
    var filterLeagueName: String? {
        didSet {
            guard filterLeagueName != oldValue else { return }
            container.settingsService.set(filterLeagueName, for: .filterLeague)
        }
    }
    var filterClubName: String? {
        didSet {
            guard filterClubName != oldValue else { return }
            container.settingsService.set(filterClubName, for: .filterClub)
        }
    }
    var filterNationality: String? {
        didSet {
            guard filterNationality != oldValue else { return }
            container.settingsService.set(filterNationality, for: .filterNationality)
        }
    }
    var filterAgeLower: Double = 17 {
        didSet {
            guard filterAgeLower != oldValue else { return }
            container.settingsService.set(filterAgeLower, for: .filterAgeLower)
        }
    }
    var filterAgeUpper: Double = 37 {
        didSet {
            guard filterAgeUpper != oldValue else { return }
            container.settingsService.set(filterAgeUpper, for: .filterAgeUpper)
        }
    }
    var filterOverallLower: Double = 45 {
        didSet {
            guard filterOverallLower != oldValue else { return }
            container.settingsService.set(filterOverallLower, for: .filterOverallLower)
        }
    }
    var filterOverallUpper: Double = 99 {
        didSet {
            guard filterOverallUpper != oldValue else { return }
            container.settingsService.set(filterOverallUpper, for: .filterOverallUpper)
        }
    }
    var favoritesOnly = false {
        didSet {
            guard favoritesOnly != oldValue else { return }
            container.settingsService.set(favoritesOnly, for: .filterFavoritesOnly)
        }
    }
    var featuredOnly = false {
        didSet {
            guard featuredOnly != oldValue else { return }
            container.settingsService.set(featuredOnly, for: .filterFeaturedOnly)
        }
    }

    // MARK: - Summary counts

    private(set) var favoriteCount = 0
    private(set) var savedComparisonCount = 0
    private(set) var customPlayerCount = 0

    // MARK: - Init

    init(container: AppContainer) {
        self.container = container
        let settings = container.settingsService
        self.sortOption = settings.defaultSort
        self.viewMode = settings.defaultViewMode
        self.filterPosition = settings.string(for: .filterPosition).flatMap(PlayerPosition.init(rawValue:))
        self.filterLeagueName = settings.string(for: .filterLeague)
        self.filterClubName = settings.string(for: .filterClub)
        self.filterNationality = settings.string(for: .filterNationality)
        self.filterAgeLower = min(max(settings.double(for: .filterAgeLower, defaultValue: 17), 17), 37)
        self.filterAgeUpper = min(max(settings.double(for: .filterAgeUpper, defaultValue: 37), 17), 37)
        self.filterOverallLower = min(max(settings.double(for: .filterOverallLower, defaultValue: 45), 45), 99)
        self.filterOverallUpper = min(max(settings.double(for: .filterOverallUpper, defaultValue: 99), 45), 99)
        self.favoritesOnly = settings.bool(for: .filterFavoritesOnly, defaultValue: false)
        self.featuredOnly = settings.bool(for: .filterFeaturedOnly, defaultValue: false)
    }

    // MARK: - Derived data

    var searchText: String {
        get { container.appState.globalSearchText }
        set { container.appState.globalSearchText = newValue }
    }

    var allPlayers: [Player] {
        container.playerRepository.combinedPlayers()
    }

    /// Exposes the repository's bundled-data load error for the error state.
    var loadErrorIfAny: PlayerDataError? {
        container.playerRepository.loadError
    }

    var featuredPlayer: Player? {
        container.playerRepository.bundledPlayers.first { $0.isFeatured }
    }

    var availableLeagues: [String] {
        container.playerRepository.leagues.map(\.name)
    }

    var availableClubs: [String] {
        container.playerRepository.clubs.map(\.name)
    }

    var availableNationalities: [String] {
        Array(Set(container.playerRepository.bundledPlayers.map(\.nationality))).sorted()
    }

    var hasActiveFilters: Bool {
        filterPosition != nil
            || filterLeagueName != nil
            || filterClubName != nil
            || filterNationality != nil
            || favoritesOnly
            || featuredOnly
            || filterAgeLower > 17
            || filterAgeUpper < 37
            || filterOverallLower > 45
            || filterOverallUpper < 99
    }

    private struct FilteredSnapshot {
        let players: [Player]
        let count: Int
    }

    private var filteredSnapshot: FilteredSnapshot {
        let searchQuery = searchText
        let players = allPlayers.filter { player in
            guard searchQuery.isEmpty || player.matchesSearch(searchQuery) else { return false }
            return matchesFilters(player)
        }
        let sorted = players.sorted(by: sortOption.areInIncreasingOrder)
        return FilteredSnapshot(players: sorted, count: sorted.count)
    }

    var filteredPlayers: [Player] { filteredSnapshot.players }

    var resultCount: Int { filteredSnapshot.count }

    func matchesFilters(_ player: Player) -> Bool {
        if let filterPosition, player.position != filterPosition {
            return false
        }
        if let filterLeagueName, player.league != filterLeagueName {
            return false
        }
        if let filterClubName, player.club != filterClubName {
            return false
        }
        if let filterNationality, player.nationality != filterNationality {
            return false
        }
        let age = Double(player.age)
        if age < filterAgeLower || age > filterAgeUpper {
            return false
        }
        let overall = Double(player.overallRating)
        if overall < filterOverallLower || overall > filterOverallUpper {
            return false
        }
        if favoritesOnly && !container.favoritesService.isFavorite(playerID: player.id) {
            return false
        }
        if featuredOnly && !player.isFeatured {
            return false
        }
        return true
    }

    func clearFilters() {
        filterPosition = nil
        filterLeagueName = nil
        filterClubName = nil
        filterNationality = nil
        filterAgeLower = 17
        filterAgeUpper = 37
        filterOverallLower = 45
        filterOverallUpper = 99
        favoritesOnly = false
        featuredOnly = false
    }

    // MARK: - Refresh

    /// Recomputes summary counts and refreshes SwiftData-backed stores.
    /// Cheap enough to call on appear.
    func refreshCountsIfNeeded() {
        let newFavoriteCount = container.favoritesService.count

        if favoriteCount != newFavoriteCount {
            favoriteCount = newFavoriteCount
        }

        let newSavedComparisonCount = (try? container.modelContext.fetchCount(FetchDescriptor<SavedComparisonRecord>())) ?? 0
        if savedComparisonCount != newSavedComparisonCount {
            savedComparisonCount = newSavedComparisonCount
        }

        let newCustomPlayerCount = container.customPlayerService.count
        if customPlayerCount != newCustomPlayerCount {
            customPlayerCount = newCustomPlayerCount
        }

        container.favoritesService.refresh()
    }

    // MARK: - Actions

    var selectedPlayer: Player? {
        guard let selectedPlayerID else { return nil }
        return container.playerRepository.player(id: selectedPlayerID)
    }

    func isFavorite(_ player: Player) -> Bool {
        container.favoritesService.isFavorite(playerID: player.id)
    }

    func toggleFavorite(_ player: Player) {
        container.favoritesService.toggleFavorite(player)
        refreshCountsIfNeeded()
    }

    func openProfile(_ player: Player) {
        container.appState.profileRequest = ProfileRequest(playerID: player.id)
    }

    func presetCompare(_ player: Player) {
        container.compareViewModel.preset(playerID: player.id)
        container.appState.selectedSection = .compare
    }

    /// Adds a player to the current squad automatically, into the first
    /// suitable empty slot. Returns whether the player was placed.
    @discardableResult
    func addToSquad(_ player: Player) -> Bool {
        let placed = container.squadBuilderViewModel.addPlayerAutomatically(player.id)
        if placed {
            container.appState.showBanner("\(player.displayName) added to the squad.")
        }
        return placed
    }

    func exportSelectedPlayer(_ player: Player? = nil) {
        guard let player = player ?? selectedPlayer else { return }
        if !container.subscriptionManager.isPremium {
            container.appState.isShowingPaywall = true
            return
        }
        ExportService.presentSavePanel(
            content: ExportService.playerSummaryText(player),
            defaultName: "\(player.displayName) - Summary.txt",
            isCSV: false
        ) { [container] error in
            container.appState.showBanner(error.localizedDescription)
        }
    }
}

