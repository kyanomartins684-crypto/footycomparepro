//
//  SettingsViewModel.swift
//  FootyComparePro
//

import Foundation
import Observation
import SwiftData

/// Thin, observable wrapper over SettingsService for SwiftUI bindings.
@MainActor
@Observable
final class SettingsViewModel {

    private let container: AppContainer

    init(container: AppContainer) {
        self.container = container
    }

    // MARK: - General

    var launchScreen: String {
        get { container.settingsService.launchScreen }
        set { container.settingsService.launchScreen = newValue }
    }

    var hapticsEnabled: Bool {
        get { container.settingsService.hapticsEnabled }
        set { container.settingsService.hapticsEnabled = newValue }
    }

    var confirmBeforeDeleting: Bool {
        get { container.settingsService.confirmBeforeDeleting }
        set { container.settingsService.confirmBeforeDeleting = newValue }
    }

    var defaultViewMode: PlayerViewMode {
        get { container.settingsService.defaultViewMode }
        set { container.settingsService.defaultViewMode = newValue }
    }

    var defaultSort: PlayerSortOption {
        get { container.settingsService.defaultSort }
        set { container.settingsService.defaultSort = newValue }
    }

    // MARK: - Appearance

    var appearance: String {
        get { container.settingsService.appearance }
        set { container.settingsService.appearance = newValue }
    }

    var accentColorName: String {
        get { container.settingsService.accentColorName }
        set { container.settingsService.accentColorName = newValue }
    }

    var compactMode: Bool {
        get { container.settingsService.compactMode }
        set { container.settingsService.compactMode = newValue }
    }

    var showRatingsInCards: Bool {
        get { container.settingsService.showRatingsInCards }
        set { container.settingsService.showRatingsInCards = newValue }
    }

    var showStatPreviewsInCards: Bool {
        get { container.settingsService.showStatPreviewsInCards }
        set { container.settingsService.showStatPreviewsInCards = newValue }
    }

    // MARK: - Subscription passthrough

    var isPremium: Bool { container.subscriptionManager.isPremium }
    var subscriptionManager: SubscriptionManager { container.subscriptionManager }
    var paywallViewModel: PaywallViewModel { container.paywallViewModel }

    // MARK: - Data operations

    func resetComparisonUsage() {
        container.usageLimitService.resetUsage()
    }

    func clearFavorites() {
        container.favoritesService.clearAll()
    }

    func clearCustomPlayers() {
        container.customPlayerService.clearAll()
        container.playerRepository.refreshCustomPlayers()
    }

    func clearSavedComparisons() {
        let descriptor = FetchDescriptor<SavedComparisonRecord>()
        if let records = try? container.modelContext.fetch(descriptor) {
            for record in records {
                container.modelContext.delete(record)
            }
        }
        try? container.modelContext.save()
    }

    func clearSquads() {
        container.squadBuilderViewModel.deleteAllSquads()
    }

    /// Full local data reset: favorites, comparisons, usage, custom players,
    /// squads and settings.
    func resetAllLocalData() {
        clearFavorites()
        clearSavedComparisons()
        clearCustomPlayers()
        clearSquads()
        container.usageLimitService.clearAllHistory()
        container.settingsService.clearAllSettings()
    }
}