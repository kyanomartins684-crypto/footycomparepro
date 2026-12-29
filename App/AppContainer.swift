//
//  AppContainer.swift
//  FootyComparePro
//

import Foundation
import Observation
import SwiftData

/// The dependency container. Constructed once at launch with the app's
/// `ModelContext`, then injected into the environment so every view and view
/// model can reach the same service instances.
@MainActor
@Observable
final class AppContainer {

    // MARK: - Persistence

    let modelContext: ModelContext

    // MARK: - Services

    let customPlayerService: CustomPlayerService
    let playerRepository: PlayerRepository
    let favoritesService: FavoritesService
    let comparisonService: ComparisonService
    let usageLimitService: UsageLimitService
    let settingsService: SettingsService
    let subscriptionManager: SubscriptionManager

    // MARK: - App state

    let appState: AppState

    // MARK: - View models (created lazily, after `self` is fully initialized)

    @ObservationIgnored private var _homeViewModel: HomeViewModel?
    @ObservationIgnored private var _playerDetailViewModel: PlayerDetailViewModel?
    @ObservationIgnored private var _compareViewModel: CompareViewModel?
    @ObservationIgnored private var _favoritesViewModel: FavoritesViewModel?
    @ObservationIgnored private var _squadBuilderViewModel: SquadBuilderViewModel?
    @ObservationIgnored private var _customPlayerViewModel: CustomPlayerViewModel?
    @ObservationIgnored private var _settingsViewModel: SettingsViewModel?
    @ObservationIgnored private var _paywallViewModel: PaywallViewModel?
    @ObservationIgnored private var _careerViewModel: CareerViewModel?
    @ObservationIgnored private var _managerViewModel: ManagerViewModel?

    var homeViewModel: HomeViewModel {
        if let viewModel = _homeViewModel { return viewModel }
        let viewModel = HomeViewModel(container: self)
        _homeViewModel = viewModel
        return viewModel
    }

    var playerDetailViewModel: PlayerDetailViewModel {
        if let viewModel = _playerDetailViewModel { return viewModel }
        let viewModel = PlayerDetailViewModel(container: self, playerID: "")
        _playerDetailViewModel = viewModel
        return viewModel
    }

    var compareViewModel: CompareViewModel {
        if let viewModel = _compareViewModel { return viewModel }
        let viewModel = CompareViewModel(container: self)
        _compareViewModel = viewModel
        return viewModel
    }

    var favoritesViewModel: FavoritesViewModel {
        if let viewModel = _favoritesViewModel { return viewModel }
        let viewModel = FavoritesViewModel(container: self)
        _favoritesViewModel = viewModel
        return viewModel
    }

    var squadBuilderViewModel: SquadBuilderViewModel {
        if let viewModel = _squadBuilderViewModel { return viewModel }
        let viewModel = SquadBuilderViewModel(container: self)
        _squadBuilderViewModel = viewModel
        return viewModel
    }

    var customPlayerViewModel: CustomPlayerViewModel {
        if let viewModel = _customPlayerViewModel { return viewModel }
        let viewModel = CustomPlayerViewModel(container: self)
        _customPlayerViewModel = viewModel
        return viewModel
    }

    var settingsViewModel: SettingsViewModel {
        if let viewModel = _settingsViewModel { return viewModel }
        let viewModel = SettingsViewModel(container: self)
        _settingsViewModel = viewModel
        return viewModel
    }

    var paywallViewModel: PaywallViewModel {
        if let viewModel = _paywallViewModel { return viewModel }
        let viewModel = PaywallViewModel(container: self)
        _paywallViewModel = viewModel
        return viewModel
    }

    var careerViewModel: CareerViewModel {
        if let viewModel = _careerViewModel { return viewModel }
        let viewModel = CareerViewModel(container: self)
        _careerViewModel = viewModel
        return viewModel
    }

    var managerViewModel: ManagerViewModel {
        if let viewModel = _managerViewModel { return viewModel }
        let viewModel = ManagerViewModel(container: self)
        _managerViewModel = viewModel
        return viewModel
    }

    // MARK: - Init

    init(modelContext: ModelContext) {
        self.modelContext = modelContext

        // Services (order matters: repositories depend on stores).
        let customPlayerService = CustomPlayerService(context: modelContext)
        self.customPlayerService = customPlayerService
        self.playerRepository = PlayerRepository(customPlayerService: customPlayerService)
        self.favoritesService = FavoritesService(context: modelContext, repository: playerRepository)
        self.comparisonService = ComparisonService()
        self.usageLimitService = UsageLimitService(context: modelContext)
        self.settingsService = SettingsService(context: modelContext)
        self.subscriptionManager = SubscriptionManager()
        self.appState = AppState()
    }

    // MARK: - Bootstrap

    /// One-time startup work: load the bundled database, refresh SwiftData
    /// stores and kick off the StoreKit product load.
    func bootstrap() {
        if settingsService.launchScreen == "home" {
            appState.selectedSection = .home
        }
        playerRepository.loadIfNeeded()
        favoritesService.refresh()
        customPlayerService.refresh()
        usageLimitService.refresh()
        squadBuilderViewModel.refreshSquads()
        homeViewModel.refreshCountsIfNeeded()
        AppReviewService.recordLaunch()

        Task { [weak self] in
            await self?.subscriptionManager.loadProductsIfNeeded()
        }
    }

    // MARK: - Navigation helpers

    func openPlayerProfile(playerID: String) {
        appState.profileRequest = ProfileRequest(playerID: playerID)
    }

    func openPaywall() {
        appState.isShowingPaywall = true
    }
}
